import 'package:flutter/material.dart';
import 'action_button_item.dart';
import 'site_payment_received_summary_box.dart';

class WorkspaceSection2Money extends StatelessWidget {
  final double lastPaidAmount;
  final double totalPaid;
  final double balanceDue;
  final VoidCallback onOpenPaymentLog;
  final VoidCallback onOpenExpenses;
  final VoidCallback onOpenWages;
  final VoidCallback onOpenRentalDays;
  final VoidCallback? onOpenAgentCommission;
  final VoidCallback? onOpenWorkerShare;
  final bool? agentCommissionPaid;
  final bool? workerSharePaid;
  final VoidCallback onOpenProfit;

  const WorkspaceSection2Money({
    super.key,
    this.lastPaidAmount = 0.0,
    required this.totalPaid,
    required this.balanceDue,
    required this.onOpenPaymentLog,
    required this.onOpenExpenses,
    required this.onOpenWages,
    required this.onOpenRentalDays,
    this.onOpenAgentCommission,
    this.onOpenWorkerShare,
    this.agentCommissionPaid,
    this.workerSharePaid,
    required this.onOpenProfit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            '2. MONEY, EXPENSES & PROFIT (വരവും ചിലവും ലാഭവും)',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF1E293B), letterSpacing: 0.5),
          ),
        ),
        SitePaymentReceivedSummaryBox(
          lastPaidAmount: lastPaidAmount,
          totalPaid: totalPaid,
          balanceDue: balanceDue,
          onOpenPaymentLog: onOpenPaymentLog,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionButtonItem(
              icon: Icons.receipt_long,
              label: 'EXPENSES',
              voiceDesc: 'സൈറ്റിലെ സാധനങ്ങൾ വാങ്ങിയതും മറ്റുമുള്ള ചിലവുകൾ രേഖപ്പെടുത്താൻ.',
              onTap: onOpenExpenses,
              bgColor: const Color(0xFFDC2626),
              textColor: Colors.white,
            ),
            ActionButtonItem(
              icon: Icons.payments,
              label: 'WAGES',
              voiceDesc: 'ജോലിക്കാരുടെ കൂലി കണക്ക് രേഖപ്പെടുത്താൻ.',
              onTap: onOpenWages,
              bgColor: const Color(0xFF2563EB),
              textColor: Colors.white,
            ),
            ActionButtonItem(
              icon: Icons.date_range,
              label: 'RENTAL DAYS',
              voiceDesc: 'സൈറ്റിലേക്ക് എടുത്ത വാടക സാധനങ്ങളുടെ ദിവസവും വാടകയും ചേർക്കാൻ.',
              onTap: onOpenRentalDays,
              bgColor: const Color(0xFF16A34A),
              textColor: Colors.white,
            ),
            if (onOpenAgentCommission != null)
              ActionButtonItem(
                icon: agentCommissionPaid == true ? Icons.check_circle : Icons.handshake_outlined,
                label: agentCommissionPaid == null ? 'AGENT COMMISSION' : (agentCommissionPaid! ? 'AGENT COMMISSION ✓' : 'AGENT COMMISSION • DUE'),
                voiceDesc: 'ഏജന്റിന് കൊടുക്കേണ്ട കമ്മീഷൻ തുക രേഖപ്പെടുത്താൻ.',
                onTap: onOpenAgentCommission!,
                bgColor: const Color(0xFF4F46E5),
                textColor: Colors.white,
              ),
            if (onOpenWorkerShare != null)
              ActionButtonItem(
                icon: workerSharePaid == true ? Icons.verified : Icons.business_center_outlined,
                label: workerSharePaid == null ? 'WORKER SITE SHARE' : (workerSharePaid! ? 'WORKER SHARE ✓' : 'WORKER SHARE • DUE'),
                voiceDesc: 'വർക്കർമാർക്ക് കൊടുക്കുന്ന സൈറ്റ് ഷെയർ കണക്കാക്കാൻ.',
                onTap: onOpenWorkerShare!,
                bgColor: const Color(0xFF0F766E),
                textColor: Colors.white,
              ),
            ActionButtonItem(
              icon: Icons.insights,
              label: 'PROFIT',
              voiceDesc: 'എല്ലാ ചിലവും കുറച്ച് ഈ സൈറ്റിലെ ആകെ ലാഭം കാണാൻ.',
              onTap: onOpenProfit,
              bgColor: const Color(0xFFD97706),
              textColor: Colors.white,
            ),
          ],
        ),
      ],
    );
  }
}
