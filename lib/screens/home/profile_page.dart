import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/auth_service.dart';
import '../../services/pcm_photo_branding_data.dart';
import '../../theme/app_theme.dart';
import '../settings/company_branding_cloud_helper.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isUploading = false;
  String _businessEmail = PcmPhotoBrandingData.defaultEmail;
  String _businessPhone = PcmPhotoBrandingData.defaultPhone;

  @override
  void initState() {
    super.initState();
    _loadBusinessContact();
  }

  Future<void> _loadBusinessContact() async {
    final email = await CompanyBrandingCloudHelper.loadEmail();
    final phone = await CompanyBrandingCloudHelper.loadPhone(PcmPhotoBrandingData.defaultPhone);
    if (mounted) setState(() { _businessEmail = email; _businessPhone = phone; });
  }

  Future<void> _pickAndUploadImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image == null) return;
    setState(() => _isUploading = true);
    final success = await AuthService.instance.updateProfilePhoto(await image.readAsBytes());
    if (!mounted) return;
    setState(() => _isUploading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Profile photo updated!' : 'Failed to update photo'), backgroundColor: success ? AppColors.resultGreen : AppColors.alertRed));
  }

  String _resolveDisplayEmail(String? authEmail) {
    final clean = (authEmail ?? '').trim();
    return (clean.isEmpty || clean.toLowerCase() == 'asmadhu299@gmail.com') ? _businessEmail : clean;
  }

  Widget _infoCard(String title, String value, IconData icon) => Container(
        padding: const EdgeInsets.all(16),
        decoration: AppStyles.neumorphicDecoration(color: Colors.white),
        child: Row(children: [
          Icon(icon, color: AppColors.border),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w900)),
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.labelColor)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final user = AuthService.instance.userData;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('USER PROFILE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)), backgroundColor: AppColors.border, foregroundColor: Colors.white, centerTitle: true),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Center(
                child: Stack(children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border, width: 3)),
                    child: CircleAvatar(radius: 60, backgroundColor: Colors.grey[200], backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null, child: user?.photoUrl == null ? const Icon(Icons.person, size: 70, color: AppColors.border) : null),
                  ),
                  if (_isUploading) const Positioned.fill(child: CircularProgressIndicator(color: AppColors.border)),
                  Positioned(bottom: 0, right: 0, child: GestureDetector(onTap: _pickAndUploadImage, child: const CircleAvatar(backgroundColor: AppColors.border, radius: 18, child: Icon(Icons.camera_alt, color: Colors.white, size: 18)))),
                ]),
              ),
              const SizedBox(height: 24),
              _infoCard('FULL NAME', user?.name ?? 'Madhusudhan', Icons.person_outline),
              const SizedBox(height: 14),
              _infoCard('PHONE NUMBER', (user?.phone.trim().isNotEmpty ?? false) ? user!.phone : _businessPhone, Icons.phone_android),
              const SizedBox(height: 14),
              _infoCard('BUSINESS NAME', 'Premium Ceiling Masters', Icons.business),
              const SizedBox(height: 14),
              _infoCard('EMAIL ADDRESS', _resolveDisplayEmail(user?.email), Icons.email_outlined),
              const SizedBox(height: 32),
              const Text('PCM WAYANAD • Project Management System', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
            ]),
          ),
        );
      },
    );
  }
}
