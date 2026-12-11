import 'notification_sound_preference_helper.dart';
import 'pcm_photo_branding_service.dart';
import 'site_arrival_push_helper.dart';
import 'site_profile_arrival_notifier_service.dart';

class NotificationChannelService {
  static final NotificationChannelService instance = NotificationChannelService._();
  NotificationChannelService._();
  bool _started = false;

  Future<void> initChannels({void Function(String unitNumber)? onSiteTap}) async {
    if (_started) return;
    _started = true;
    await PcmPhotoBrandingService.ensureLoaded();
    await NotificationSoundPreferenceHelper.ensureLoaded();
    await SiteArrivalPushHelper.init(onTapPayload: onSiteTap);
    await SiteProfileArrivalNotifierService.instance.startMonitoring();
  }
}
