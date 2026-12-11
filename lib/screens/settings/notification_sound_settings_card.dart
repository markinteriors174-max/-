import 'package:flutter/material.dart';
import '../../services/notification_sound_preference_helper.dart';
import '../../theme/app_theme.dart';

class NotificationSoundSettingsCard extends StatefulWidget {
  const NotificationSoundSettingsCard({super.key});

  @override
  State<NotificationSoundSettingsCard> createState() => _NotificationSoundSettingsCardState();
}

class _NotificationSoundSettingsCardState extends State<NotificationSoundSettingsCard> {
  @override
  void initState() {
    super.initState();
    NotificationSoundPreferenceHelper.ensureLoaded();
  }

  Future<void> _selectAndPreview(String soundKey) async {
    await NotificationSoundPreferenceHelper.setPreferredSound(soundKey);
    await NotificationSoundPreferenceHelper.playPreferredSound(overrideKey: soundKey);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Site Folder arrival sound updated ($soundKey)'), duration: const Duration(seconds: 2)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: NotificationSoundPreferenceHelper.selectedSound,
      builder: (_, current, __) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.25)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Flexible(
                child: Text('SITE FOLDER ARRIVAL SOUND', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.border)),
              ),
              TextButton.icon(
                onPressed: () => NotificationSoundPreferenceHelper.playPreferredSound(overrideKey: current),
                icon: const Icon(Icons.volume_up, size: 16, color: AppColors.primaryButton),
                label: const Text('TEST', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
              ),
            ]),
            const Text('Played when a client creates a profile on the website and it arrives in Site Folder.', style: TextStyle(fontSize: 11, color: Colors.black54)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey(current),
              initialValue: NotificationSoundPreferenceHelper.resolveSoundKey(current),
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Preferred Notification Sound', border: OutlineInputBorder(), isDense: true),
              items: NotificationSoundPreferenceHelper.options.map((o) => DropdownMenuItem(value: o.key, child: Text(o.label, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) { if (v != null) _selectAndPreview(v); },
            ),
          ]),
        );
      },
    );
  }
}
