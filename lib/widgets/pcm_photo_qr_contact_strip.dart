import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/pcm_photo_branding_service.dart';

class PcmPhotoQrContactStrip extends StatefulWidget {
  final bool compact;
  final bool ultraCompact;
  const PcmPhotoQrContactStrip({super.key, this.compact = false, this.ultraCompact = false});

  @override
  State<PcmPhotoQrContactStrip> createState() => _PcmPhotoQrContactStripState();
}

class _PcmPhotoQrContactStripState extends State<PcmPhotoQrContactStrip> {
  @override
  void initState() {
    super.initState();
    PcmPhotoBrandingService.ensureLoaded();
  }

  Widget _linkRow(String label, String url, Color accent, double fs) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: widget.ultraCompact ? 3 : 4, vertical: 0.5),
            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(3)),
            child: Text(label, style: TextStyle(color: Colors.white, fontSize: fs, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: Text(
              url,
              maxLines: widget.compact ? 1 : 2,
              softWrap: !widget.compact,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.94), fontSize: fs, fontWeight: FontWeight.w600, height: 1.1),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PcmPhotoBrandingData>(
      valueListenable: PcmPhotoBrandingService.notifier,
      builder: (_, data, __) {
        final qrSize = widget.ultraCompact ? 26.0 : (widget.compact ? 34.0 : 52.0);
        final fs = widget.ultraCompact ? 5.5 : (widget.compact ? 6.5 : 8.2);
        return Container(
          padding: EdgeInsets.symmetric(horizontal: widget.ultraCompact ? 4 : 7, vertical: widget.ultraCompact ? 2.5 : 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.45), width: 0.7),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.phone, color: Colors.amber.shade300, size: fs + 2.8),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      data.phoneNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.amber.shade200, fontSize: fs + 1.6, fontWeight: FontWeight.w900),
                    ),
                  ),
                ]),
                const SizedBox(height: 1.5),
                if (data.youtubeEnabled && data.youtubeUrl.isNotEmpty) ...[_linkRow('YT', data.youtubeUrl, const Color(0xFFB91C1C), fs), const SizedBox(height: 1)],
                if (data.facebookEnabled && data.facebookUrl.isNotEmpty) ...[_linkRow('FB', data.facebookUrl, const Color(0xFF1D4ED8), fs), const SizedBox(height: 1)],
                if (data.instagramEnabled && data.instagramUrl.isNotEmpty) _linkRow('IG', data.instagramUrl, const Color(0xFF9333EA), fs),
              ]),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: QrImageView(data: data.qrPayload, version: QrVersions.auto, padding: EdgeInsets.zero, size: qrSize, backgroundColor: Colors.white),
            ),
          ]),
        );
      },
    );
  }
}
