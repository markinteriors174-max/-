import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../call_screen.dart';

class ProjectHeaderCallSheet {
  static void _startCall(BuildContext context, String channel, bool isVideo) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CallScreen(channelName: channel, isVideoCall: isVideo)),
    );
  }

  static void show(BuildContext context, String channel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('SELECT CALL TYPE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.border)),
          const SizedBox(height: 20),
          ListTile(
            leading: const CircleAvatar(backgroundColor: AppColors.primaryButton, child: Icon(Icons.phone, color: Colors.white)),
            title: const Text('VOICE CALL', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Free Internet Voice Call'),
            onTap: () {
              Navigator.pop(ctx);
              _startCall(context, channel, false);
            },
          ),
          ListTile(
            leading: const CircleAvatar(backgroundColor: AppColors.border, child: Icon(Icons.videocam, color: Colors.white)),
            title: const Text('VIDEO CALL', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('High-Quality Video Call'),
            onTap: () {
              Navigator.pop(ctx);
              _startCall(context, channel, true);
            },
          ),
          const SizedBox(height: 10),
        ]),
      ),
    );
  }
}
