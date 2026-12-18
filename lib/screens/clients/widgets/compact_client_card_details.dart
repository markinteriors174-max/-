import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../helpers/extra_work/extra_work_storage_helper.dart';

class CompactClientCardDetails extends StatefulWidget {
  final Client client;

  const CompactClientCardDetails({
    super.key,
    required this.client,
  });

  @override
  State<CompactClientCardDetails> createState() => _CompactClientCardDetailsState();
}

class _CompactClientCardDetailsState extends State<CompactClientCardDetails> {
  double _extraWorkTotal = 0.0;

  @override
  void initState() {
    super.initState();
    ExtraWorkStorageHelper.revision.addListener(_loadExtraWork);
    _loadExtraWork();
  }

  @override
  void dispose() {
    ExtraWorkStorageHelper.revision.removeListener(_loadExtraWork);
    super.dispose();
  }

  Future<void> _loadExtraWork() async {
    final list = await ExtraWorkStorageHelper.loadExtraWork(widget.client.unitNumber);
    final tot = ExtraWorkStorageHelper.computeApprovedTotal(list);
    if (mounted) setState(() => _extraWorkTotal = tot);
  }

  @override
  Widget build(BuildContext context) {
    final client = widget.client;
    final effTotal = client.totalContractAmount + _extraWorkTotal;
    final effBalance = client.balanceDue + _extraWorkTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          client.clientName.toUpperCase(),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.border, letterSpacing: 0.4),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            if (client.siteLocation.isNotEmpty) ...[
              const Icon(Icons.location_on, size: 13, color: AppColors.labelColor),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  client.siteLocation,
                  style: const TextStyle(color: AppColors.labelColor, fontSize: 11, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
            ],
            if (client.phoneNumber.isNotEmpty) ...[
              const Icon(Icons.phone, size: 12, color: Colors.black45),
              const SizedBox(width: 3),
              Text(
                client.phoneNumber,
                style: const TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        const Divider(height: 1, thickness: 1, color: Colors.black12),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total: ₹${CalculatorUtils.formatIndianCurrency(effTotal)}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 12),
            ),
            Text(
              'Balance: ₹${CalculatorUtils.formatIndianCurrency(effBalance)}',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: effBalance > 0 ? AppColors.alertRed : const Color(0xFF166534),
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
