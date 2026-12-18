import 'package:flutter/material.dart';

class SiteMaterialPickerFields extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final List<Map<String, dynamic>> itemsForCategory;
  final String selectedItemName;
  final ValueChanged<String> onItemNameChanged;
  final bool isCustomItem;
  final TextEditingController customNameCtrl;

  const SiteMaterialPickerFields({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.itemsForCategory,
    required this.selectedItemName,
    required this.onItemNameChanged,
    required this.isCustomItem,
    required this.customNameCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category (ഡിസ്‌പാച്ച് കാറ്റഗറി)', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
        const SizedBox(height: 3),
        DropdownButtonFormField<String>(
          initialValue: categories.contains(selectedCategory) ? selectedCategory : (categories.isNotEmpty ? categories.first : null),
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          ),
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12),
          items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (val) {
            if (val != null) onCategoryChanged(val);
          },
        ),
        const SizedBox(height: 10),
        const Text('Item Name (സാധനം)', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
        const SizedBox(height: 3),
        DropdownButtonFormField<String>(
          initialValue: isCustomItem ? '+ Custom / Add New Item' : (itemsForCategory.any((i) => i['name'] == selectedItemName) ? selectedItemName : '+ Custom / Add New Item'),
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          ),
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12),
          items: [
            ...itemsForCategory.map((i) => DropdownMenuItem<String>(
                  value: i['name'] as String,
                  child: Text(i['name'] as String, overflow: TextOverflow.ellipsis),
                )),
            const DropdownMenuItem<String>(
              value: '+ Custom / Add New Item',
              child: Text('➕ Custom / Add New Item', style: TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.bold)),
            ),
          ],
          onChanged: (val) {
            if (val != null) onItemNameChanged(val);
          },
        ),
        if (isCustomItem) ...[
          const SizedBox(height: 8),
          TextField(
            controller: customNameCtrl,
            style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12.5),
            decoration: InputDecoration(
              labelText: 'Type Custom Item Name',
              labelStyle: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
            ),
          ),
        ],
      ],
    );
  }
}
