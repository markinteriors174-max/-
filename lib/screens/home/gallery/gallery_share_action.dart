import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../utils/calculator_utils.dart';
import '../../clients/helpers/client_site_photos_service.dart';
import 'gallery_image_exporter.dart';
import 'gallery_photo_item.dart';
import 'gallery_share_dialogs.dart';
import 'gallery_site_link_service.dart';

class GalleryShareAction {
  static Future<void> run(BuildContext context, GalleryPhotoItem photo) async {
    final target = await GalleryShareDialogs.pickShareTarget(context, photo);
    if (target == null || !context.mounted) return;

    if (target.client != null) {
      await GallerySiteLinkService.attachPhotoToSiteRoom(
        client: target.client!,
        photo: photo,
        roomName: target.roomName,
        width: target.width,
        length: target.length,
        unitLabel: target.unitLabel,
        rate: target.rate,
        amount: target.amount,
        roomEntryIndex: target.itemIndex,
        designs: target.designs,
      );
      ClientSitePhotosService.notifyChanged();
    }

    final pngBytes = await GalleryImageExporter.renderAnnotatedPng(
      source: photo.source,
      roomName: target.roomName,
      width: target.width,
      length: target.length,
      unitLabel: target.unitLabel,
      rate: target.rate,
      amount: target.amount,
      clientName: target.client?.clientName ?? '',
      boardName: photo.boardName,
      designs: target.designs,
    );
    if (pngBytes.isEmpty || !context.mounted) return;

    final safeRoom = target.roomName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final dims = (target.width > 0 && target.length > 0) ? '${target.width.toStringAsFixed(2)}×${target.length.toStringAsFixed(2)} ${target.unitLabel}' : '';
    final price = target.amount > 0 ? ' • ₹${CalculatorUtils.formatIndianCurrency(target.amount)}' : '';
    final caption = '${target.roomName}${dims.isNotEmpty ? ' ($dims)' : ''}$price${target.client != null ? ' — ${target.client!.clientName}' : ''}';

    try {
      await Share.shareXFiles([XFile.fromData(pngBytes, mimeType: 'image/png', name: 'PCM_$safeRoom.png')], text: caption);
      if (context.mounted && target.client != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Attached & shared for ${target.client!.clientName} • ${target.roomName}'), backgroundColor: Colors.green),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Prepared photo for ${target.roomName}')));
      }
    }
  }
}
