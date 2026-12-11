import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_widget.dart';

class ClientProfileFormCard extends StatelessWidget {
  final TextEditingController nameCtrl, phoneCtrl, locCtrl;
  final Uint8List? pickedBytes;
  final String existingPhoto;
  final String? errorText;
  final bool isSaving, showCancel;
  final VoidCallback onPickPhoto, onSave;
  final VoidCallback? onCancelEdit;

  const ClientProfileFormCard({
    super.key, required this.nameCtrl, required this.phoneCtrl, required this.locCtrl,
    this.pickedBytes, this.existingPhoto = '', this.errorText, required this.isSaving,
    this.showCancel = false, required this.onPickPhoto, required this.onSave, this.onCancelEdit,
  });

  Widget _avatar() {
    if (pickedBytes != null && pickedBytes!.isNotEmpty) {
      return ClipOval(child: Image.memory(pickedBytes!, width: 92, height: 92, fit: BoxFit.cover));
    }
    if (existingPhoto.isNotEmpty) {
      return ClipOval(child: SizedBox(width: 92, height: 92, child: GalleryImageWidget(source: existingPhoto, iconSize: 40)));
    }
    return CircleAvatar(radius: 46, backgroundColor: Colors.amber.shade50, child: const Icon(Icons.person, size: 46, color: AppColors.border));
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label, prefixIcon: Icon(icon, size: 18, color: AppColors.border),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), isDense: true,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppStyles.neumorphicDecoration(color: Colors.white),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        const Text('Premium Ceiling Masters • PCM WAYANAD', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.border, letterSpacing: 0.6)),
        const SizedBox(height: 12),
        Center(
          child: Stack(children: [
            _avatar(),
            Positioned(
              bottom: 0, right: 0,
              child: InkWell(
                onTap: isSaving ? null : onPickPhoto,
                child: const CircleAvatar(radius: 16, backgroundColor: AppColors.border, child: Icon(Icons.camera_alt, color: Colors.white, size: 16)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        TextField(controller: nameCtrl, enabled: !isSaving, decoration: _dec('Full Name (പേര്)', Icons.person_outline)),
        const SizedBox(height: 10),
        TextField(controller: phoneCtrl, enabled: !isSaving, keyboardType: TextInputType.phone, decoration: _dec('Phone Number (ഫോൺ നമ്പർ)', Icons.phone_outlined)),
        const SizedBox(height: 10),
        TextField(controller: locCtrl, enabled: !isSaving, decoration: _dec('Location / Address (സ്ഥലം)', Icons.location_on_outlined)),
        if ((errorText ?? '').isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(errorText!, style: const TextStyle(color: AppColors.alertRed, fontSize: 11.5, fontWeight: FontWeight.w700))),
        const SizedBox(height: 14),
        SizedBox(
          height: 46,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: isSaving ? null : onSave,
            icon: isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save_outlined, size: 18),
            label: Text(isSaving ? 'Saving Updates...' : 'Save Profile', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
          ),
        ),
        if (showCancel && onCancelEdit != null) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: isSaving ? null : onCancelEdit, child: const Text('Cancel Edit', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ]),
    );
  }
}
