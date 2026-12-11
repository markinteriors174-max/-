import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../helpers/client_site_photo_entry.dart';
import '../helpers/client_site_photo_group_helper.dart';
import '../helpers/client_site_photos_service.dart';
import '../helpers/site_folder_calculator_bridge.dart';
import 'client_site_photo_card.dart';
import 'client_site_photo_fullscreen.dart';
import 'site_folder_add_item_dialog.dart';

class SiteFolderRoomVersionsScreen extends StatefulWidget {
  final Client client;
  final String roomTitle;
  const SiteFolderRoomVersionsScreen({super.key, required this.client, required this.roomTitle});

  @override
  State<SiteFolderRoomVersionsScreen> createState() => _SiteFolderRoomVersionsScreenState();
}

class _SiteFolderRoomVersionsScreenState extends State<SiteFolderRoomVersionsScreen> {
  List<ClientSitePhotoEntry> _versions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    ClientSitePhotosService.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() { ClientSitePhotosService.revision.removeListener(_load); super.dispose(); }

  Future<void> _load() async {
    final all = await ClientSitePhotosService.loadPhotosForClient(widget.client);
    final onlyRoom = ClientSitePhotoGroupHelper.versionsForRoom(all, widget.roomTitle);
    if (mounted) setState(() { _versions = onlyRoom; _loading = false; });
  }

  Future<void> _confirmDelete(ClientSitePhotoEntry entry) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Delete Version / Photo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      content: Text('Remove this edit of ${widget.roomTitle}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: AppColors.alertRed, foregroundColor: Colors.white), child: const Text('DELETE')),
      ],
    ));
    if (ok == true) await ClientSitePhotosService.removeAttachedPhoto(widget.client, entry);
  }

  @override
  Widget build(BuildContext context) {
    final cols = MediaQuery.of(context).size.width >= 900 ? 3 : (MediaQuery.of(context).size.width >= 540 ? 2 : 1);
    final activeAmt = _versions.isNotEmpty ? _versions.first.amount : 0.0;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
        title: Text('${widget.roomTitle} (${_versions.length})', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        actions: [
          TextButton.icon(onPressed: () => SiteFolderAddItemDialog.show(context, client: widget.client, initialRoomName: widget.roomTitle), icon: const Icon(Icons.add, color: Colors.white, size: 16), label: const Text('ADD EDIT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11))),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.border))
              : _versions.isEmpty
                  ? Center(child: Text('No edits left for ${widget.roomTitle}.', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)))
                  : GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.78),
                      itemCount: _versions.length,
                      itemBuilder: (_, i) => ClientSitePhotoCard(
                        entry: _versions[i],
                        versionBadge: i == 0 ? 'LATEST (v${_versions.length})' : 'v${_versions.length - i}',
                        onTapPreview: () => ClientSitePhotoFullscreen.show(context, _versions[i]),
                        onEditEntry: _versions[i].isSiteProgress ? null : () => SiteFolderCalculatorBridge.openPhotoInCalculator(context, client: widget.client, entry: _versions[i]),
                        onDeleteAttached: () => _confirmDelete(_versions[i]),
                      ),
                    ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(color: Color(0xFFECFDF5), border: Border(top: BorderSide(color: Color(0xFF16A34A), width: 1.5))),
          child: SafeArea(top: false, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text('${widget.roomTitle.toUpperCase()} • LATEST ACTIVE', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: Color(0xFF166534)))),
            Text('₹${CalculatorUtils.formatIndianCurrency(activeAmt)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF15803D))),
          ])),
        ),
      ]),
    );
  }
}
