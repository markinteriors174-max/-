import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';

class SiteMaterialFormFields {
  static Widget buildTextField(String label, TextEditingController controller, {bool isNum = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: isNum ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.labelColor, fontWeight: FontWeight.bold, fontSize: 12),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }

  static Widget buildUnitDropdown(String value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
      decoration: InputDecoration(
        labelText: 'Unit',
        labelStyle: const TextStyle(color: AppColors.labelColor, fontWeight: FontWeight.bold, fontSize: 12),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      items: items.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
      onChanged: onChanged,
    );
  }
}
