import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_widget.dart';
import 'client_photos_badge.dart';
import 'profile_avatar_preview_dialog.dart';
import 'project_header_call_sheet.dart';
import 'project_header_top_bar.dart';

class ProjectHeaderCard extends StatelessWidget {
  final Client client;
  final bool isEditing;
  final TextEditingController nameController, phoneController, locationController;
  final String status;
  final List<String> selectedWorkers;
  final VoidCallback onAssignWorkers, onToggleEdit;
  final ValueChanged<String?> onStatusChanged;
  final bool isSaving;

  const ProjectHeaderCard({
    super.key, required this.client, required this.isEditing, required this.nameController,
    required this.phoneController, required this.locationController, required this.status,
    required this.selectedWorkers, required this.onAssignWorkers, required this.onStatusChanged,
    required this.onToggleEdit, required this.isSaving,
  });

  Widget _buildAvatar(BuildContext context) {
    final src = client.clientSelfie.trim();
    if (src.isEmpty) {
      return const CircleAvatar(radius: 20, child: Icon(Icons.person, color: AppColors.border));
    }
    return GestureDetector(
      onTap: () => ProfileAvatarPreviewDialog.show(context, source: src, title: client.clientName),
      child: ClipOval(
        child: SizedBox(width: 40, height: 40, child: GalleryImageWidget(source: src, iconSize: 20, cacheWidth: 120)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPin = client.latitude != null && client.longitude != null;
    final workersText = selectedWorkers.isEmpty ? 'NO ASSIGNED WORKERS' : 'WORKERS: ${selectedWorkers.join(', ').toUpperCase()}';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ProjectHeaderTopBar(unitNumber: client.unitNumber, status: status, hasPin: hasPin, isEditing: isEditing, isSaving: isSaving, onStatusChanged: onStatusChanged, onToggleEdit: onToggleEdit),
      const SizedBox(height: 10),
      Row(children: [
        _buildAvatar(context),
        const SizedBox(width: 12),
        Expanded(
          child: isEditing
              ? Column(children: [
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name', isDense: true)),
                  TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone', isDense: true)),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(client.clientName.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.border)),
                  Text('Phone: ${client.phoneNumber}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.bold)),
                ]),
        ),
        if (!isEditing)
          IconButton(icon: const Icon(Icons.phone_in_talk, color: AppColors.resultGreen, size: 24), onPressed: () => ProjectHeaderCallSheet.show(context, client.unitNumber)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        const Icon(Icons.location_on, size: 14, color: AppColors.labelColor),
        const SizedBox(width: 4),
        Expanded(child: isEditing ? TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Location', isDense: true)) : Text(client.siteLocation, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.labelColor, fontSize: 11, fontWeight: FontWeight.bold))),
      ]),
      Row(children: [
        const Icon(Icons.engineering, size: 14, color: AppColors.border),
        const SizedBox(width: 4),
        Expanded(child: Text(workersText, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.border, fontSize: 10, fontWeight: FontWeight.bold))),
        if (!isEditing) IconButton(icon: const Icon(Icons.group_add, color: AppColors.border, size: 18), onPressed: onAssignWorkers),
      ]),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 6, children: [ClientPhotosBadge(client: client)]),
    ]);
  }
}
