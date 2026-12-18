import 'package:flutter/material.dart';
import '../../calculator_controller.dart';
import 'multi_rate_tier_card.dart';
import 'multi_rate_tier_dialog.dart';
import 'multi_rate_tier_header.dart';

class QuickAddMultiRateTiersWidget extends StatefulWidget {
  final CalculatorController ctrl;
  final String currentRoomName;

  const QuickAddMultiRateTiersWidget({
    super.key,
    required this.ctrl,
    required this.currentRoomName,
  });

  @override
  State<QuickAddMultiRateTiersWidget> createState() => _QuickAddMultiRateTiersWidgetState();
}

class _QuickAddMultiRateTiersWidgetState extends State<QuickAddMultiRateTiersWidget> {
  CalculatorController get ctrl => widget.ctrl;
  final Map<String, TextEditingController> _tierRateControllers = {};

  @override
  void initState() {
    super.initState();
    ctrl.addListener(_onCtrlChanged);
  }

  @override
  void dispose() {
    ctrl.removeListener(_onCtrlChanged);
    for (var c in _tierRateControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onCtrlChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MultiRateTierHeader(
          currentRoomName: widget.currentRoomName,
          onAdd: () => MultiRateTierDialog.showAddTierDialog(
            context,
            (name, rate, channel, board) {
              ctrl.addTier(name, rate, channel, board);
              setState(() {});
            },
          ),
          onSync: () {
            ctrl.syncTiersWithMaster();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Multi-Rate Tiers synced with Master Rates'),
                duration: Duration(seconds: 2),
                backgroundColor: Color(0xFF2E7D32),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: ctrl,
          builder: (context, child) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: ctrl.rateTiers.asMap().entries.map((entry) {
                  return MultiRateTierCard(
                    tier: entry.value,
                    index: entry.key,
                    ctrl: ctrl,
                    rateControllers: _tierRateControllers,
                    onStateChanged: () => setState(() {}),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ],
    );
  }
}
