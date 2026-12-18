import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import 'action_button_item.dart';

class WorkspaceSection3Operations extends StatelessWidget {
  final bool hasPin;
  final bool isPinning;
  final VoidCallback onPinLocation;
  final VoidCallback? onOpenMaterials;
  final int materialsCount;
  final VoidCallback onOpenAttendance;
  final VoidCallback? onOpenSitePhotos;
  final int photosCount;
  final VoidCallback onLiveUpdate;

  const WorkspaceSection3Operations({
    super.key,
    required this.hasPin,
    required this.isPinning,
    required this.onPinLocation,
    this.onOpenMaterials,
    this.materialsCount = 0,
    required this.onOpenAttendance,
    this.onOpenSitePhotos,
    this.photosCount = 0,
    required this.onLiveUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            '3. SITE OPERATIONS & PHOTOS (സൈറ്റ് വിവരങ്ങളും ഫോട്ടോകളും)',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF1E293B), letterSpacing: 0.5),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionButtonItem(
              icon: Icons.pin_drop,
              label: isPinning ? 'PINNING GPS...' : (hasPin ? 'RE-PIN GPS' : 'PIN GPS'),
              voiceDesc: 'സൈറ്റിന്റെ കൃത്യമായ ഗൂഗിൾ മാപ്പ് ലൊക്കേഷൻ സേവ് ചെയ്യാൻ.',
              onTap: isPinning ? () {} : onPinLocation,
              bgColor: Colors.white,
              textColor: AppColors.border,
              borderColor: AppColors.border,
            ),
            if (onOpenMaterials != null)
              ActionButtonItem(
                icon: Icons.inventory_2_outlined,
                label: materialsCount > 0 ? 'MATERIALS ($materialsCount)' : 'MATERIALS',
                voiceDesc: 'സൈറ്റിൽ ഓർഡർ ചെയ്തതും വന്നതുമായ സാധനങ്ങളുടെ കണക്ക് വെക്കാൻ.',
                onTap: onOpenMaterials!,
                bgColor: const Color(0xFF0284C7),
                textColor: Colors.white,
              ),
            ActionButtonItem(
              icon: Icons.engineering,
              label: 'ATTENDANCE',
              voiceDesc: 'ജോലിക്കാരുടെ ഹാജർ രേഖപ്പെടുത്താൻ.',
              onTap: onOpenAttendance,
              bgColor: Colors.purple.shade700,
              textColor: Colors.white,
            ),
            if (onOpenSitePhotos != null)
              ActionButtonItem(
                icon: Icons.photo_library_outlined,
                label: photosCount > 0 ? 'SITE PHOTOS ($photosCount)' : 'SITE PHOTOS',
                voiceDesc: 'സൈറ്റിന്റെ മുൻപും ശേഷവുമുള്ള ഫോട്ടോകൾ സേവ് ചെയ്യാൻ.',
                onTap: onOpenSitePhotos!,
                bgColor: const Color(0xFF7C3AED),
                textColor: Colors.white,
              ),
            ActionButtonItem(
              icon: Icons.sync,
              label: 'LIVE UPDATE',
              voiceDesc: 'സൈറ്റിന്റെ തത്സമയ വിവരങ്ങൾ അപ്ഡേറ്റ് ചെയ്യാൻ.',
              onTap: onLiveUpdate,
              bgColor: Colors.amber.shade800,
              textColor: Colors.white,
            ),
          ],
        ),
      ],
    );
  }
}
