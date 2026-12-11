import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../helpers/client_profile_portal_service.dart';
import 'profile_avatar_preview_dialog.dart';

class ClientProfileHeaderAvatar extends StatelessWidget {
  const ClientProfileHeaderAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: ClientProfilePortalService.activePhotoNotifier,
      builder: (_, photo, __) {
        final hasPhoto = (photo ?? '').trim().isNotEmpty;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: GestureDetector(
            onTap: !hasPhoto ? null : () => ProfileAvatarPreviewDialog.show(context, source: photo!, title: 'Profile Photo'),
            child: ClipOval(
              child: Container(
                width: 34,
                height: 34,
                color: Colors.amber.shade100,
                child: hasPhoto
                    ? GalleryImageWidget(source: photo!, fit: BoxFit.cover, iconSize: 18)
                    : Center(
                        child: Text(
                          ClientProfilePortalService.activeInitialNotifier.value,
                          style: const TextStyle(color: AppColors.border, fontWeight: FontWeight.w900),
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
