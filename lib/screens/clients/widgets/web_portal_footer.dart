import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../theme/app_theme.dart';
import '../../auth/email_login_screen.dart';

class WebPortalFooter extends StatelessWidget {
  const WebPortalFooter({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 44,
            errorBuilder: (_, __, ___) => const Icon(Icons.architecture, size: 36, color: AppColors.border),
          ),
          const SizedBox(height: 8),
          const Text(
            'PREMIUM CEILING MASTER | WAYANAD',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF3E2723)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'MOB: 93 83 40 61 85  •  Email: markinteriors174@gmail.com',
            style: TextStyle(fontSize: 11, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _SocialBtn(
                icon: Icons.play_circle_fill,
                label: 'YouTube',
                color: Colors.red.shade700,
                onTap: () => _openUrl('https://www.youtube.com/@PerimeteCeilingmasters'),
              ),
              _SocialBtn(
                icon: Icons.camera_alt_outlined,
                label: 'Instagram',
                color: Colors.pink.shade600,
                onTap: () => _openUrl('https://www.instagram.com/premiumceilingmasters'),
              ),
              _SocialBtn(
                icon: Icons.facebook,
                label: 'Facebook',
                color: Colors.blue.shade700,
                onTap: () => _openUrl('https://www.facebook.com/'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmailLoginScreen())),
            icon: const Icon(Icons.engineering_outlined, size: 16),
            label: const Text('Worker / Staff Login', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.border,
              side: BorderSide(color: Colors.grey.shade300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SocialBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
