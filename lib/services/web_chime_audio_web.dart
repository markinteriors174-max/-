// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:js' as js;

class WebChimeAudio {
  static bool _unlocked = false;

  static void unlock() {
    if (_unlocked) return;
    try {
      js.context.callMethod('eval', [
        '''
        (function() {
          window._pcmAudioCtx = window._pcmAudioCtx || new (window.AudioContext || window.webkitAudioContext)();
          if (window._pcmAudioCtx.state === 'suspended') {
            window._pcmAudioCtx.resume();
          }
        })();
        '''
      ]);
      _unlocked = true;
    } catch (_) {}
  }

  static Future<bool> playDoubleChime() async {
    try {
      unlock();
      js.context.callMethod('eval', [
        '''
        (function() {
          var ctx = window._pcmAudioCtx || new (window.AudioContext || window.webkitAudioContext)();
          window._pcmAudioCtx = ctx;
          if (ctx.state === 'suspended') { ctx.resume(); }
          function chime(startOffset, freq) {
            var osc = ctx.createOscillator();
            var gain = ctx.createGain();
            osc.type = 'sine';
            osc.frequency.setValueAtTime(freq, ctx.currentTime + startOffset);
            gain.gain.setValueAtTime(0.001, ctx.currentTime + startOffset);
            gain.gain.exponentialRampToValueAtTime(0.28, ctx.currentTime + startOffset + 0.02);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + startOffset + 0.35);
            osc.connect(gain);
            gain.connect(ctx.destination);
            osc.start(ctx.currentTime + startOffset);
            osc.stop(ctx.currentTime + startOffset + 0.36);
          }
          chime(0.0, 880);
          chime(0.18, 1174.66);
        })();
        '''
      ]);
      return true;
    } catch (_) {
      return false;
    }
  }
}
