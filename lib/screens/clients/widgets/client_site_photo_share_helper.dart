import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../home/gallery/gallery_image_exporter.dart';
import '../helpers/client_site_photo_entry.dart';

class ClientSitePhotoShareHelper {
  static Future<void> share(BuildContext context, ClientSitePhotoEntry entry) async {
    final png = await GalleryImageExporter.renderAnnotatedPng(
      source: entry.source,
      roomName: entry.roomName,
      width: entry.width,
      length: entry.length,
      unitLabel: entry.unitLabel,
      rate: entry.rate,
      amount: entry.amount,
      clientName: entry.clientName,
      boardName: entry.boardName,
      designs: entry.designs,
    );
    if (png.isEmpty || !context.mounted) return;
    final safeRoom = entry.roomName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final caption = [entry.roomName, entry.rateText, entry.dimensionsText, entry.priceText].where((s) => s.isNotEmpty).join(' • ');
    try {
      await Share.shareXFiles([XFile.fromData(png, mimeType: 'image/png', name: 'PCM_$safeRoom.png')], text: caption);
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Prepared ${entry.roomName} image for export')));
    }
  }
}
