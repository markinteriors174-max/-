import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../theme/app_theme.dart';
import '../helpers/client_delete_dialog_helper.dart';

class CompactClientCardHeader extends StatelessWidget {
  final Client client;
  final VoidCallback onRefresh;

  const CompactClientCardHeader({
    super.key,
    required this.client,
    required this.onRefresh,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'finished':
        return const Color(0xFF166534);
      case 'in progress':
      case 'boarding':
      case 'framing':
        return Colors.blue.shade700;
      case 'planning':
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(client.status);
    final hasPin = client.latitude != null && client.longitude != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  ClientService.normalizeUnitNumber(client.unitNumber),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  client.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 9.5,
                  ),
                ),
              ),
              if (hasPin) ...[
                const SizedBox(width: 6),
                const Icon(Icons.gps_fixed, size: 13, color: AppColors.resultGreen),
              ],
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.alertRed, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              splashRadius: 18,
              tooltip: 'Move to Trash',
              onPressed: () {
                ClientDeleteDialogHelper.confirmAndDelete(
                  context: context,
                  client: client,
                  onRefresh: onRefresh,
                );
              },
            ),
            const SizedBox(width: 2),
            const Icon(Icons.chevron_right, color: AppColors.border, size: 20),
          ],
        ),
      ],
    );
  }
}
