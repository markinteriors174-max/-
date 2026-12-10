import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ProjectHeaderTopBar extends StatelessWidget {
  final String unitNumber;
  final String status;
  final bool hasPin;
  final bool isEditing;
  final bool isSaving;
  final ValueChanged<String?> onStatusChanged;
  final VoidCallback onToggleEdit;

  const ProjectHeaderTopBar({
    super.key,
    required this.unitNumber,
    required this.status,
    required this.hasPin,
    required this.isEditing,
    required this.isSaving,
    required this.onStatusChanged,
    required this.onToggleEdit,
  });

  static String _normalizeStatus(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'active') return 'Active';
    if (lower == 'completed') return 'Completed';
    return 'Pending';
  }

  Widget _siteBadge() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
        decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(5)),
        child: Text('SITE: $unitNumber', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 9.5), maxLines: 1, overflow: TextOverflow.ellipsis),
      );

  Widget _statusControl(String safeStatus) => PopupMenuButton<String>(
        enabled: !isEditing,
        tooltip: 'Project Status',
        padding: EdgeInsets.zero,
        onSelected: onStatusChanged,
        itemBuilder: (_) => const ['Pending', 'Active', 'Completed'].map((st) => PopupMenuItem<String>(value: st, child: Text(st.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))).toList(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(border: Border.all(color: AppColors.border.withValues(alpha: 0.25)), borderRadius: BorderRadius.circular(5)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: Text(safeStatus.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.border, fontSize: 9.5))),
            const SizedBox(width: 1),
            const Icon(Icons.arrow_drop_down, size: 14, color: AppColors.border),
          ]),
        ),
      );

  Widget _trailingActions() => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(icon: Icon(isEditing ? Icons.save : Icons.edit, color: AppColors.border, size: 15), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 22, minHeight: 22), onPressed: isSaving ? null : onToggleEdit, tooltip: isEditing ? 'Save' : 'Edit'),
        const SizedBox(width: 3),
        Icon(hasPin ? Icons.gps_fixed : Icons.gps_off, size: 11, color: hasPin ? AppColors.resultGreen : AppColors.alertRed),
        const SizedBox(width: 2),
        Text(hasPin ? 'PINNED' : 'NO GPS', style: TextStyle(color: hasPin ? AppColors.resultGreen : AppColors.alertRed, fontSize: 8.5, fontWeight: FontWeight.bold)),
      ]);

  @override
  Widget build(BuildContext context) {
    final safeStatus = _normalizeStatus(status);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: [
      Flexible(child: Row(mainAxisSize: MainAxisSize.min, children: [Flexible(flex: 4, child: _siteBadge()), const SizedBox(width: 6), Flexible(flex: 2, child: _statusControl(safeStatus))])),
      const SizedBox(width: 6),
      _trailingActions(),
    ]);
  }
}
