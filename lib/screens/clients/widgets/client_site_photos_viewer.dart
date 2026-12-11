import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../helpers/client_site_photo_entry.dart';
import '../helpers/client_site_photo_group_helper.dart';
import '../helpers/client_site_photos_service.dart';
import '../helpers/site_folder_calculator_bridge.dart';
import 'client_site_photo_card.dart';
import 'site_folder_add_item_dialog.dart';
import 'site_folder_room_versions_screen.dart';

class ClientSitePhotosViewer extends StatefulWidget {
  final Client client;
  const ClientSitePhotosViewer({super.key, required this.client});

  @override
  State<ClientSitePhotosViewer> createState() => _ClientSitePhotosViewerState();
}

class _ClientSitePhotosViewerState extends State<ClientSitePhotosViewer> {
  List<ClientSitePhotoEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); ClientSitePhotosService.revision.addListener(_load); _load(); }

  @override
  void dispose() { ClientSitePhotosService.revision.removeListener(_load); super.dispose(); }

  Future<void> _load() async {
    final list = await ClientSitePhotosService.loadPhotosForClient(widget.client);
    if (mounted) setState(() { _entries = list; _loading = false; });
  }

  Future<void> _confirmRemove(ClientSitePhotoEntry entry) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Remove Room Photo / Item', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      content: Text('Delete latest ${entry.roomName} edit from this Site Folder list?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: AppColors.alertRed, foregroundColor: Colors.white), child: const Text('REMOVE')),
      ],
    ));
    if (ok == true) await ClientSitePhotosService.removeAttachedPhoto(widget.client, entry);
  }

  @override
  Widget build(BuildContext context) {
    final cols = MediaQuery.of(context).size.width >= 900 ? 3 : (MediaQuery.of(context).size.width >= 540 ? 2 : 1);
    final groups = ClientSitePhotoGroupHelper.groupByRoom(_entries);
    final pricedCount = groups.where((g) => g.latest.amount > 0).length;
    final total = ClientSitePhotoGroupHelper.computeFrontTotal(groups);
    final totalLabel = pricedCount <= 1 ? 'ROOM TOTAL' : 'ROOMS TOTAL ($pricedCount)';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
        title: Text('${widget.client.clientName} • Rooms (${groups.length})', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        actions: [
          TextButton.icon(onPressed: () => SiteFolderAddItemDialog.show(context, client: widget.client), icon: const Icon(Icons.add, color: Colors.white, size: 16), label: const Text('ADD ITEM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11))),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load, tooltip: 'Refresh Photos'),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.border))
              : groups.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.photo_library_outlined, size: 54, color: AppColors.border),
                      const SizedBox(height: 12),
                      Text('No items yet for ${widget.client.clientName}.', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.border)),
                      const SizedBox(height: 6),
                      const Text('Tap ADD ITEM above or Share from Photo Gallery to add Plain, Cove, Center, and room photos.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
                    ])))
                  : RefreshIndicator(onRefresh: _load, child: GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.78),
                      itemCount: groups.length,
                      itemBuilder: (_, i) {
                        final g = groups[i], latest = g.latest;
                        return ClientSitePhotoCard(entry: latest, versionBadge: g.versions.length > 1 ? '${g.versions.length} Edits • Latest' : null, onTapPreview: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SiteFolderRoomVersionsScreen(client: widget.client, roomTitle: g.roomTitle))), onEditEntry: latest.isSiteProgress ? null : () => SiteFolderCalculatorBridge.openPhotoInCalculator(context, client: widget.client, entry: latest), onDeleteAttached: () => _confirmRemove(latest));
                      })),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(color: Color(0xFFECFDF5), border: Border(top: BorderSide(color: Color(0xFF16A34A), width: 1.5))),
          child: SafeArea(top: false, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(totalLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF166534)))),
            Text('₹${CalculatorUtils.formatIndianCurrency(total)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF15803D))),
          ])),
        ),
      ]),
    );
  }
}
