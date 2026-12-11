import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../helpers/client_profile_portal_service.dart';

class ClientProfileDeleteButton extends StatelessWidget {
  final SubmittedClientProfile profile;
  final bool isDeleting;
  final Future<void> Function() onDeleteConfirmed;

  const ClientProfileDeleteButton({
    super.key,
    required this.profile,
    required this.isDeleting,
    required this.onDeleteConfirmed,
  });

  Future<void> _handleTap(BuildContext context) async {
    if (isDeleting) return;
    if (profile.balanceDue > 0) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(children: [
            Icon(Icons.lock_outline, color: AppColors.alertRed),
            SizedBox(width: 8),
            Expanded(child: Text('Deletion Locked', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
          ]),
          content: Text('Payment clearance required. Please pay the remaining Balance Due of ₹${profile.balanceDue.toStringAsFixed(0)} before deleting your account.'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
        ),
      );
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Text('Delete account & site profile for "${profile.name}"? Payment balance is ₹0 (cleared).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.alertRed, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('DELETE ACCOUNT'),
          ),
        ],
      ),
    );
    if (ok == true) await onDeleteConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final locked = profile.balanceDue > 0;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: locked ? Colors.amber.shade50 : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: (locked ? Colors.amber.shade700 : AppColors.alertRed).withValues(alpha: 0.4)),
      ),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: locked ? Colors.amber.shade900 : AppColors.alertRed,
          side: BorderSide(color: locked ? Colors.amber.shade700 : AppColors.alertRed),
        ),
        onPressed: isDeleting ? null : () => _handleTap(context),
        icon: isDeleting ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(locked ? Icons.lock_outline : Icons.delete_forever_outlined, size: 17),
        label: Text(
          locked ? 'Delete Account Locked (Balance Due: ₹${profile.balanceDue.toStringAsFixed(0)})' : 'Delete Account',
          maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ),
    );
  }
}
