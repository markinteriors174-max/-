import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import 'compact_client_card_details.dart';
import 'compact_client_card_header.dart';

class CompactClientCardWidget extends StatelessWidget {
  final Client client;
  final VoidCallback onRefresh;
  final VoidCallback onTap;

  const CompactClientCardWidget({
    super.key,
    required this.client,
    required this.onRefresh,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CompactClientCardHeader(client: client, onRefresh: onRefresh),
                const SizedBox(height: 10),
                CompactClientCardDetails(client: client),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
