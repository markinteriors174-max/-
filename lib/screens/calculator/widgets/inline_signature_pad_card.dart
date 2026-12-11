import 'dart:convert';
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/safe_preferences.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_widget.dart';

class InlineSignaturePadCard extends StatefulWidget {
  const InlineSignaturePadCard({super.key});
  @override
  State<InlineSignaturePadCard> createState() => _InlineSignaturePadCardState();
}

class _InlineSignaturePadCardState extends State<InlineSignaturePadCard> {
  final List<Offset?> _points = [];
  String _savedDataUri = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SafePreferences.getInstance();
    final local = (prefs?.getString('signature_path') ?? '').trim();
    if (local.isNotEmpty && mounted) setState(() => _savedDataUri = local);
  }

  Future<void> _saveSignature() async {
    if (_points.isEmpty) return;
    setState(() => _saving = true);
    try {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec, const Rect.fromLTWH(0, 0, 300, 100));
      final paint = Paint()..color = Colors.black..strokeWidth = 2.6..strokeCap = StrokeCap.round;
      for (int i = 0; i < _points.length - 1; i++) {
        if (_points[i] != null && _points[i + 1] != null) canvas.drawLine(_points[i]!, _points[i + 1]!, paint);
      }
      final img = await rec.endRecording().toImage(300, 100);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      if (bytes != null) {
        final uri = 'data:image/png;base64,${base64Encode(bytes.buffer.asUint8List())}';
        final prefs = await SafePreferences.getInstance();
        await prefs?.setString('signature_path', uri);
        if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
          await FirebaseFirestore.instance.collection('app_settings').doc('company_bank_details').set({'signatureDataUri': uri, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)).timeout(const Duration(seconds: 4));
        }
        if (mounted) setState(() { _savedDataUri = uri; _points.clear(); });
      }
    } catch (_) {}
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _clear() async {
    _points.clear();
    final prefs = await SafePreferences.getInstance();
    await prefs?.remove('signature_path');
    setState(() => _savedDataUri = '');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber.shade300)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        const Text('Sign Here (Digital Signature)', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.border)),
        const SizedBox(height: 4),
        Container(
          height: 80,
          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.black12)),
          child: _savedDataUri.isNotEmpty && _points.isEmpty
              ? Center(child: SizedBox(height: 64, child: GalleryImageWidget(source: _savedDataUri, fit: BoxFit.contain, iconSize: 28)))
              : GestureDetector(
                  onPanUpdate: (d) => setState(() => _points.add(d.localPosition)),
                  onPanEnd: (_) => setState(() => _points.add(null)),
                  child: CustomPaint(painter: _SigPainter(_points), size: Size.infinite),
                ),
        ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          TextButton(onPressed: _clear, style: TextButton.styleFrom(minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)), child: const Text('Clear', style: TextStyle(fontSize: 11, color: Colors.red))),
          const SizedBox(width: 6),
          ElevatedButton(onPressed: _saving ? null : _saveSignature, style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white, minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5)), child: Text(_saving ? 'Saving...' : 'Save Signature', style: const TextStyle(fontSize: 11))),
        ]),
      ]),
    );
  }
}

class _SigPainter extends CustomPainter {
  final List<Offset?> points;
  _SigPainter(this.points);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.black..strokeWidth = 2.4..strokeCap = StrokeCap.round;
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) canvas.drawLine(points[i]!, points[i + 1]!, p);
    }
  }
  @override
  bool shouldRepaint(_SigPainter old) => true;
}
