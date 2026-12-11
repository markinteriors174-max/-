import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../widgets/payment_terms_three_stage_card.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../helpers/client_profile_portal_service.dart';
import 'client_profile_delete_button.dart';
import 'profile_avatar_preview_dialog.dart';

class ClientProfileStatusCard extends StatelessWidget {
  final SubmittedClientProfile profile;
  final bool isDeleting;
  final VoidCallback onEditProfile, onNewInquiry;
  final Future<void> Function() onDeleteAccount;

  const ClientProfileStatusCard({
    super.key, required this.profile, this.isDeleting = false,
    required this.onEditProfile, required this.onNewInquiry, required this.onDeleteAccount,
  });

  Widget _badge(String text, Color fg, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 10.5, fontWeight: FontWeight.w900)),
      );

  Widget _metric(String label, double val, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
          child: Column(children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: color)),
            Text('₹ ${val > 0 ? CalculatorUtils.formatIndianCurrency(val) : '0'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: color)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hasEstimate = profile.netTotal > 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.neumorphicDecoration(color: Colors.white),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.spaceBetween, children: [
          _badge('Submitted Profile / Quotation Status', const Color(0xFF166534), const Color(0xFFDCFCE7)),
          _badge(hasEstimate ? profile.status.toUpperCase() : 'QUOTATION PENDING', AppColors.border, Colors.amber.shade100),
        ]),
        const SizedBox(height: 8),
        const Text('Premium Ceiling Masters • PCM WAYANAD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.border)),
        const SizedBox(height: 10),
        Row(children: [
          GestureDetector(
            onTap: profile.photoSource.isEmpty
                ? null
                : () => ProfileAvatarPreviewDialog.show(context, source: profile.photoSource, title: profile.name),
            child: ClipOval(child: Container(width: 54, height: 54, color: Colors.amber.shade50, child: profile.photoSource.isNotEmpty ? GalleryImageWidget(source: profile.photoSource, fit: BoxFit.cover, iconSize: 26) : const Icon(Icons.verified_user_outlined, color: AppColors.border, size: 26))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Flexible(child: Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.border))),
                const SizedBox(width: 6),
                InkWell(
                  onTap: profile.photoSource.isNotEmpty
                      ? () => ProfileAvatarPreviewDialog.show(context, source: profile.photoSource, title: profile.name)
                      : onEditProfile,
                  child: Icon(
                    profile.photoSource.isNotEmpty ? Icons.photo_camera : Icons.add_a_photo_outlined,
                    size: 17,
                    color: profile.photoSource.isNotEmpty ? AppColors.border : Colors.black45,
                  ),
                ),
              ]),
              Text('Phone: ${profile.maskedPhone} • ${profile.location}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Colors.black87, fontWeight: FontWeight.w600)),
              Text('Site ID: ${profile.unitNumber}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.resultGreen, fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
        if (profile.appliedTiers.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: profile.appliedTiers.map((t) => _badge(t, AppColors.border, Colors.amber.shade50)).toList()),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            const Text('Project Account & Payment Summary', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.border)),
            const SizedBox(height: 8),
            Row(children: [_metric('Total Contract', profile.netTotal, AppColors.border), const SizedBox(width: 6), _metric('Advance Paid', profile.advancePaid, AppColors.resultGreen), const SizedBox(width: 6), _metric('Balance Due', profile.balanceDue, profile.balanceDue > 0 ? AppColors.alertRed : AppColors.border)]),
            const SizedBox(height: 6),
            Text(hasEstimate ? 'Contact: 9383406185 • markinteriors174@gmail.com' : 'Quotation Pending — Amounts appear after Admin calculation. Contact: markinteriors174@gmail.com', style: const TextStyle(fontSize: 10.5, color: Colors.black54)),
          ]),
        ),
        const SizedBox(height: 10),
        PaymentTermsThreeStageCard(quotationTotal: profile.netTotal, totalPaid: profile.advancePaid),
        const SizedBox(height: 12),
        ClientProfileDeleteButton(profile: profile, isDeleting: isDeleting, onDeleteConfirmed: onDeleteAccount),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 8, children: [
          ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white), onPressed: onEditProfile, icon: const Icon(Icons.edit_outlined, size: 16), label: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5))),
          OutlinedButton.icon(onPressed: onNewInquiry, icon: const Icon(Icons.refresh, size: 16), label: const Text('New Inquiry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5))),
        ]),
      ]),
    );
  }
}
