import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import 'gallery_photo_item.dart';
import 'gallery_room_entry_picker.dart';
import 'gallery_site_link_service.dart';

class GalleryShareDialogs {
  static Future<GalleryRoomTarget?> pickShareTarget(BuildContext context, GalleryPhotoItem photo) async {
    final choice = await showDialog<dynamic>(context: context, builder: (_) => _ClientPickerDialog(photo: photo));
    if (choice == null || !context.mounted) return null;
    if (choice == 'DIRECT') {
      return GalleryRoomTarget(roomName: photo.roomName.isNotEmpty ? photo.roomName : photo.title, width: photo.widthM ?? 0, length: photo.lengthM ?? 0, unitLabel: photo.unitLabel, rate: photo.rate, amount: photo.amount);
    }
    if (choice is Client) {
      return showDialog<GalleryRoomTarget>(context: context, builder: (_) => GalleryRoomEntryPicker(client: choice, photo: photo));
    }
    return null;
  }
}

class _ClientPickerDialog extends StatefulWidget {
  final GalleryPhotoItem photo;
  const _ClientPickerDialog({required this.photo});

  @override
  State<_ClientPickerDialog> createState() => _ClientPickerDialogState();
}

class _ClientPickerDialogState extends State<_ClientPickerDialog> {
  List<Client> _clients = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    GallerySiteLinkService.loadSiteClients().then((list) {
      if (mounted) setState(() { _clients = list; _loading = false; });
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = _clients.where((c) => c.clientName.toLowerCase().contains(q) || c.unitNumber.toLowerCase().contains(q)).toList();
    return AlertDialog(
      title: const Text('Share Photo to Site Client', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900)),
      content: SizedBox(
        width: 350,
        height: 360,
        child: Column(children: [
          ListTile(
            dense: true,
            tileColor: Colors.amber.shade50,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.amber.shade300)),
            leading: const Icon(Icons.share_outlined, color: AppColors.border),
            title: const Text('Direct Share (No Client Link)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
            subtitle: const Text('Export photo with room dimensions & PCM watermark', style: TextStyle(fontSize: 10.5)),
            onTap: () => Navigator.pop(context, 'DIRECT'),
          ),
          const SizedBox(height: 8),
          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search Site Folder client...', isDense: true, border: OutlineInputBorder()), onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 6),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : (filtered.isEmpty
                    ? const Center(child: Text('No Site Folder clients found.', style: TextStyle(color: Colors.black54)))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final c = filtered[i];
                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.folder_shared_outlined, color: AppColors.border),
                            title: Text(c.clientName.isNotEmpty ? c.clientName : c.unitNumber, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text('${c.unitNumber}${c.siteLocation.isNotEmpty ? ' • ${c.siteLocation}' : ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                            onTap: () => Navigator.pop(context, c),
                          );
                        },
                      )),
          ),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL'))],
    );
  }
}
