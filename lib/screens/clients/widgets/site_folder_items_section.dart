import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../helpers/client_site_photo_entry.dart';
import '../helpers/client_site_photo_group_helper.dart';
import '../helpers/client_site_photos_service.dart';
import '../helpers/site_folder_calculator_bridge.dart';
import 'site_folder_add_item_dialog.dart';
import 'site_folder_item_row.dart';
import 'site_folder_room_versions_screen.dart';

class SiteFolderItemsSection extends StatefulWidget {
  final Client client;
  const SiteFolderItemsSection({super.key, required this.client});

  @override
  State<SiteFolderItemsSection> createState() => _SiteFolderItemsSectionState();
}

class _SiteFolderItemsSectionState extends State<SiteFolderItemsSection> {
  List<ClientSitePhotoEntry> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    ClientSitePhotosService.revision.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(SiteFolderItemsSection old) {
    super.didUpdateWidget(old);
    if (old.client.unitNumber != widget.client.unitNumber) _load();
  }

  @override
  void dispose() { ClientSitePhotosService.revision.removeListener(_load); super.dispose(); }

  Future<void> _load() async {
    final rows = await ClientSitePhotosService.loadPhotosForClient(widget.client);
    if (mounted) setState(() { _items = rows; _loading = false; });
  }

  Future<void> _deleteItem(ClientSitePhotoEntry item) async =>
      ClientSitePhotosService.removeAttachedPhoto(widget.client, item);

  @override
  Widget build(BuildContext context) {
    final groups = ClientSitePhotoGroupHelper.groupByRoom(_items);
    final pricedCount = groups.where((g) => g.latest.amount > 0).length;
    final total = ClientSitePhotoGroupHelper.computeFrontTotal(groups);
    final totalLabel = pricedCount <= 1 ? 'ROOM TOTAL' : 'ROOMS TOTAL ($pricedCount)';
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border.withValues(alpha: 0.22))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(child: Text('SITE WORK & ROOMS (${groups.length})', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10.5, color: AppColors.border, letterSpacing: 0.4))),
          const SizedBox(width: 6),
          TextButton.icon(
            style: TextButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
            onPressed: () => SiteFolderAddItemDialog.show(context, client: widget.client),
            icon: const Icon(Icons.add, size: 13),
            label: const Text('ADD ITEM', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900)),
          ),
        ]),
        if (_loading)
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))))
        else if (groups.isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('No work/photo items added yet. Tap ADD ITEM for Plain, Cove, Center or photos.', style: TextStyle(fontSize: 10.5, color: Colors.black54)))
        else ...[
          const SizedBox(height: 8),
          ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: groups.length, separatorBuilder: (_, __) => const SizedBox(height: 6), itemBuilder: (_, i) {
            final g = groups[i];
            return SiteFolderItemRow(item: g.latest, versionCount: g.versions.length, onOpenRoom: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SiteFolderRoomVersionsScreen(client: widget.client, roomTitle: g.roomTitle))), onEdit: () => SiteFolderCalculatorBridge.openPhotoInCalculator(context, client: widget.client, entry: g.latest), onDelete: () => _deleteItem(g.latest));
          }),
        ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.4))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(totalLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10.5, color: Color(0xFF166534)))),
            Text('₹${CalculatorUtils.formatIndianCurrency(total)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: Color(0xFF15803D))),
          ]),
        ),
      ]),
    );
  }
}
