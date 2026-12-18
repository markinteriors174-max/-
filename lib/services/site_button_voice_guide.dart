import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class SiteButtonVoiceGuide {
  static final SiteButtonVoiceGuide instance = SiteButtonVoiceGuide._init();
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  SiteButtonVoiceGuide._init();

  Future<void> _initTts() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('ml-IN');
      await _tts.setSpeechRate(0.40);
      await _tts.setPitch(1.0);
      _initialized = true;
    } catch (e) {
      debugPrint('TTS Init notice: $e');
    }
  }

  Future<void> speak(BuildContext context, String title, String malayalamText) async {
    try {
      await _tts.stop();
      await _initTts();
      await _tts.speak(malayalamText);
    } catch (e) {
      debugPrint('TTS Speak notice: $e');
    }

    if (context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.volume_up_rounded, color: Colors.amber, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$title: $malayalamText',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF0F172A),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }
}
