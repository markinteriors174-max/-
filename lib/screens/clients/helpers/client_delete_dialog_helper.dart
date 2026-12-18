import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../services/site_folder_stream_service.dart';
import '../../../theme/app_theme.dart';

class ClientDeleteDialogHelper {
  static Future<void> confirmAndDelete({
    required BuildContext context,
    required Client client,
    required VoidCallback onRefresh,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.delete_outline, color: AppColors.alertRed, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Move this site folder to Trash?',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.border,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to move site folder ${client.unitNumber} (${client.clientName}) to Trash?',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'CANCEL',
                style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.alertRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);
                final docId = client.id;
                final unitId = client.unitNumber;

                // 1. INSTANT OPTIMISTIC IN-MEMORY & STREAM REMOVAL (0ms)
                SiteFolderStreamService.instance.invalidateDeletedUnit(unitId, phone: client.phoneNumber, altId: docId);
                onRefresh();

                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Site folder moved to Trash'),
                    backgroundColor: AppColors.alertRed,
                    duration: Duration(seconds: 2),
                  ),
                );

                try {
                  await ClientService.instance.softDeleteClient(
                    docId,
                    unitNumber: unitId,
                    client: client,
                  ).timeout(
                    const Duration(seconds: 8),
                    onTimeout: () {
                      debugPrint('softDeleteClient timed out for $docId');
                    },
                  );
                } catch (e) {
                  debugPrint('Error soft-deleting site folder: $e');
                  SiteFolderStreamService.instance.restoreDeletedUnit(unitId);
                  onRefresh();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Error moving site folder to Trash: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('DELETE', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
