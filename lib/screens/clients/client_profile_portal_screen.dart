import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../services/auth_service.dart';
import '../../../theme/app_theme.dart';
import 'helpers/client_profile_portal_service.dart';
import 'widgets/client_profile_delete_button.dart';
import 'widgets/client_profile_form_card.dart';
import 'widgets/client_profile_header_avatar.dart';
import 'widgets/client_profile_status_card.dart';

class ClientProfilePortalScreen extends StatefulWidget {
  final SubmittedClientProfile? initialSubmitted;
  const ClientProfilePortalScreen({super.key, this.initialSubmitted});
  @override
  State<ClientProfilePortalScreen> createState() => _ClientProfilePortalScreenState();
}

class _ClientProfilePortalScreenState extends State<ClientProfilePortalScreen> {
  final _nameCtrl = TextEditingController(), _phoneCtrl = TextEditingController(), _locCtrl = TextEditingController();
  SubmittedClientProfile? _submitted;
  Uint8List? _pickedBytes;
  String _existingPhoto = '';
  String? _errorText;
  bool _isSaving = false, _isEditing = false, _isDeleting = false, _loading = true;

  @override
  void initState() { super.initState(); _initStateData(); }

  @override
  void didUpdateWidget(ClientProfilePortalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSubmitted != oldWidget.initialSubmitted && widget.initialSubmitted != null) {
      setState(() { _submitted = widget.initialSubmitted; _isEditing = false; _loading = false; _clearRawInputs(); });
    }
  }

  Future<void> _initStateData() async {
    final saved = widget.initialSubmitted ?? await ClientProfilePortalService.loadActiveProfile(authUser: AuthService.instance.userData);
    if (mounted) setState(() { _submitted = saved; _isEditing = false; _loading = false; });
  }

  @override
  void dispose() { _nameCtrl.dispose(); _phoneCtrl.dispose(); _locCtrl.dispose(); super.dispose(); }
  void _clearRawInputs() { _nameCtrl.clear(); _phoneCtrl.clear(); _locCtrl.clear(); _pickedBytes = null; _existingPhoto = ''; _errorText = null; }

  Future<void> _pickPhoto() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 960, maxHeight: 960, imageQuality: 70);
      if (f != null && mounted) { final b = await f.readAsBytes(); if (mounted) setState(() { _pickedBytes = b; _errorText = null; }); }
    } catch (_) {}
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final name = _nameCtrl.text.trim(), phone = _phoneCtrl.text.trim(), loc = _locCtrl.text.trim();
    if (name.isEmpty || phone.replaceAll(RegExp(r'\D'), '').length < 8 || loc.isEmpty) { setState(() => _errorText = 'Please enter Full Name, Phone Number, and Location (സ്ഥലം).'); return; }
    setState(() { _isSaving = true; _errorText = null; });
    try {
      final authUid = AuthService.instance.userData?.uid != 'master-admin-bypass' ? (AuthService.instance.userData?.uid ?? '') : '';
      final saved = await ClientProfilePortalService.saveOrUpdateProfile(name: name, phone: phone, location: loc, uid: _submitted?.uid.isNotEmpty == true ? _submitted!.uid : authUid, imageBytes: _pickedBytes, existingPhoto: _existingPhoto, existingId: _submitted?.id, existingUnit: _submitted?.unitNumber);
      if (!mounted) return;
      setState(() { _submitted = saved; _isEditing = false; _isSaving = false; _clearRawInputs(); });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: AppColors.resultGreen, content: Text('Profile saved cleanly! Showing confirmation & status.')));
    } catch (_) { if (mounted) setState(() { _isSaving = false; _errorText = 'Unable to save profile right now. Please try again.'; }); }
  }

  Future<void> _deleteAccount() async {
    final s = _submitted; if (s == null || _isDeleting) return;
    setState(() => _isDeleting = true);
    try {
      await ClientProfilePortalService.deleteProfileAccount(s);
      if (mounted) { setState(() { _submitted = null; _isEditing = false; _isDeleting = false; _clearRawInputs(); }); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: AppColors.resultGreen, content: Text('Account deleted cleanly.'))); }
    } catch (e) { if (mounted) { setState(() => _isDeleting = false); ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: AppColors.alertRed, content: Text('$e'))); } }
  }

  Future<void> _logout() async {
    await ClientProfilePortalService.clearSubmitted(scopeUid: _submitted?.uid);
    if (mounted) setState(() { _submitted = null; _isEditing = false; _clearRawInputs(); });
  }

  @override
  Widget build(BuildContext context) {
    final showForm = _submitted == null || _isEditing;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Client Profile - PCM Wayanad', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)), backgroundColor: AppColors.border, foregroundColor: Colors.white, actions: [const ClientProfileHeaderAvatar(), IconButton(tooltip: 'Logout / Reset', icon: const Icon(Icons.logout_rounded), onPressed: _logout)]),
      body: _loading ? const Center(child: CircularProgressIndicator(color: AppColors.border)) : SingleChildScrollView(padding: const EdgeInsets.all(16), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: showForm
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ClientProfileFormCard(nameCtrl: _nameCtrl, phoneCtrl: _phoneCtrl, locCtrl: _locCtrl, pickedBytes: _pickedBytes, existingPhoto: _existingPhoto, errorText: _errorText, isSaving: _isSaving, showCancel: _submitted != null, onPickPhoto: _pickPhoto, onSave: _saveProfile, onCancelEdit: () => setState(() { _isEditing = false; _clearRawInputs(); })),
              if (_submitted != null) ...[const SizedBox(height: 12), ClientProfileDeleteButton(profile: _submitted!, isDeleting: _isDeleting, onDeleteConfirmed: _deleteAccount)],
            ])
          : ClientProfileStatusCard(profile: _submitted!, isDeleting: _isDeleting, onEditProfile: () { final s = _submitted!; setState(() { _nameCtrl.text = s.name; _phoneCtrl.text = s.phone; _locCtrl.text = s.location; _existingPhoto = s.photoSource; _pickedBytes = null; _isEditing = true; }); }, onNewInquiry: _logout, onDeleteAccount: _deleteAccount)))),
    );
  }
}
