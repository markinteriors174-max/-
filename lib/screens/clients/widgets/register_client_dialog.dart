import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_compressor.dart';
import '../helpers/client_profile_lookup_helper.dart';

class RegisterClientDialog extends StatefulWidget {
  const RegisterClientDialog({super.key});
  static Future<void> show(BuildContext context) => showDialog<void>(context: context, builder: (_) => const RegisterClientDialog());

  @override
  State<RegisterClientDialog> createState() => _RegisterClientDialogState();
}

class _RegisterClientDialogState extends State<RegisterClientDialog> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _photoUri = '';
  bool _saving = false;

  @override
  void dispose() { _nameCtrl.dispose(); _phoneCtrl.dispose(); _locCtrl.dispose(); _emailCtrl.dispose(); super.dispose(); }

  Future<void> _pickPhoto() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 960, maxHeight: 960, imageQuality: 65);
      if (f == null) return;
      final uri = await GalleryImageCompressor.compressToDataUri(await f.readAsBytes());
      if (mounted) setState(() => _photoUri = uri);
    } catch (_) {}
  }

  Future<void> _register() async {
    final name = _nameCtrl.text.trim(), phone = _phoneCtrl.text.trim(), loc = _locCtrl.text.trim(), email = _emailCtrl.text.trim();
    if (name.isEmpty || phone.isEmpty || loc.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in all registration fields.'), backgroundColor: AppColors.alertRed));
      return;
    }
    setState(() => _saving = true);
    final existing = await ClientProfileLookupHelper.findExistingByPhone(phone, preferredId: email);
    final unit = existing?.unitNumber.isNotEmpty == true ? existing!.unitNumber : 'pcm-ms-${1000 + Random().nextInt(9000)}';
    final client = Client(
      id: existing?.id.isNotEmpty == true ? existing!.id : unit,
      clientName: name, phoneNumber: phone, siteLocation: loc, unitNumber: unit,
      clientSelfie: _photoUri.isNotEmpty ? _photoUri : (existing?.clientSelfie ?? ''),
      totalContractAmount: existing?.totalContractAmount ?? 0, advanceReceived: existing?.advanceReceived ?? 0,
      totalLaborCost: existing?.totalLaborCost ?? 0, createdAt: existing?.createdAt ?? DateTime.now(), email: email,
    );
    await ClientService.instance.addClient(client);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(side: const BorderSide(color: AppColors.border, width: 2), borderRadius: BorderRadius.circular(15)),
      title: const Text('Register New Client', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.border)),
      content: SingleChildScrollView(child: SizedBox(width: 340, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: _nameCtrl, decoration: AppStyles.inputDecoration('Client Name'), textCapitalization: TextCapitalization.words),
        const SizedBox(height: 12),
        TextField(controller: _phoneCtrl, decoration: AppStyles.inputDecoration('Phone Number'), keyboardType: TextInputType.phone),
        const SizedBox(height: 12),
        TextField(controller: _locCtrl, decoration: AppStyles.inputDecoration('Site Location / Address'), textCapitalization: TextCapitalization.words),
        const SizedBox(height: 12),
        TextField(controller: _emailCtrl, decoration: AppStyles.inputDecoration('Email Address'), keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: _pickPhoto, icon: Icon(_photoUri.isEmpty ? Icons.add_a_photo_outlined : Icons.check_circle_outline, size: 16), label: Text(_photoUri.isEmpty ? 'Upload Site / Profile Photo' : 'Photo Selected • Replace', maxLines: 1, overflow: TextOverflow.ellipsis))),
          if (_photoUri.isNotEmpty) IconButton(icon: const Icon(Icons.close, size: 18, color: AppColors.alertRed), tooltip: 'Remove Photo', onPressed: () => setState(() => _photoUri = '')),
        ]),
      ]))),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('CANCEL', style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), onPressed: _saving ? null : _register, child: Text(_saving ? 'SAVING...' : 'REGISTER')),
      ],
    );
  }
}
