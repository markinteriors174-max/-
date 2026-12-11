import 'package:flutter/material.dart';
import 'brand_picker_item_tile.dart';
import 'custom_brand_menu_helper.dart';

class BrandPickerSheet extends StatefulWidget {
  final String title;
  final List<String> brands;
  final String? currentBrand;
  final bool isChannel;
  const BrandPickerSheet({super.key, required this.title, required this.brands, this.currentBrand, required this.isChannel});

  @override
  State<BrandPickerSheet> createState() => _BrandPickerSheetState();
}

class _BrandPickerSheetState extends State<BrandPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  late List<String> _allBrands;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _allBrands = widget.brands.toSet().toList();
    CustomBrandMenuHelper.mergedBrands(base: _allBrands, isChannel: widget.isChannel).then((m) { if (mounted) setState(() => _allBrands = m); });
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _triggerAddBrand() async {
    final added = await CustomBrandMenuHelper.promptAndSaveCustomBrand(context, isChannel: widget.isChannel);
    if (added != null && added.isNotEmpty && mounted) {
      if (!_allBrands.contains(added)) setState(() => _allBrands.add(added));
      Navigator.pop(context, added);
    }
  }

  Widget _insideAddRow() => Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFD97706), width: 1.4)),
        child: Material(color: Colors.transparent, child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: _triggerAddBrand,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11), child: Row(children: [
            const Icon(Icons.add_circle_outline, color: Color(0xFFB45309), size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.isChannel ? '+ Add Brand (Custom Channel)' : '+ Add Brand (Custom Board)', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF92400E)))),
            const Icon(Icons.arrow_forward_ios, size: 13, color: Color(0xFFB45309)),
          ])),
        )),
      );

  @override
  Widget build(BuildContext context) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = q.isEmpty ? _allBrands : _allBrands.where((b) => b.toLowerCase().contains(q)).toList();
    final showInsideAdd = CustomBrandMenuHelper.isWebOrDesktop;
    final hasExactMatch = _allBrands.any((b) => b.toLowerCase() == q);
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(children: [
        Center(child: Container(margin: const EdgeInsets.only(top: 10, bottom: 6), width: 44, height: 4.5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Row(children: [
          Icon(widget.isChannel ? Icons.architecture : Icons.layers, color: const Color(0xFFD4AF37), size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)))),
          IconButton(icon: const Icon(Icons.close, color: Colors.grey), onPressed: () => Navigator.pop(context)),
        ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: TextField(controller: _searchCtrl, onChanged: (v) => setState(() => _searchQuery = v), decoration: InputDecoration(hintText: widget.isChannel ? 'Search channel brand...' : 'Search board brand...', prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37), size: 20), isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))))),
        if (q.isNotEmpty && !hasExactMatch) ListTile(dense: true, tileColor: const Color(0xFFFEF3C7), leading: const Icon(Icons.add_circle, color: Color(0xFFB45309)), title: Text('Use Custom Brand: "${_searchQuery.trim()}"', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF92400E))), onTap: () => Navigator.pop(context, _searchQuery.trim())),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: filtered.length + (showInsideAdd ? 1 : 0),
            itemBuilder: (_, index) {
              if (showInsideAdd && index == 0) return _insideAddRow();
              final brand = filtered[showInsideAdd ? index - 1 : index];
              if (brand == 'More' || brand == 'Other') return _insideAddRow();
              return BrandPickerItemTile(brand: brand, index: index, isCurrent: widget.currentBrand != null && widget.currentBrand!.toLowerCase() == brand.toLowerCase(), isChannel: widget.isChannel, onSelect: () => Navigator.pop(context, brand), onEdited: (edited) => Navigator.pop(context, edited));
            },
          ),
        ),
      ]),
    );
  }
}
