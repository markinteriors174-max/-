import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../services/database_service.dart';
import '../../models/quotation.dart';
import '../../services/client_service.dart';
import '../../utils/calculator_utils.dart';
import 'project_edit_controller.dart';
import 'helpers/quotation_version_helper.dart';
import '../../providers/navigation_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => false;

  void _showVersionHistoryModal(BuildContext context, String clientKey, List<Quotation> versions) {
    final firstQuote = versions.first;
    final displayName = firstQuote.clientName.trim().isNotEmpty ? firstQuote.clientName.toUpperCase() : 'SITE DRAFT';
    final displayPhone = firstQuote.clientPhone.isNotEmpty ? firstQuote.clientPhone : 'No Phone';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.75,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.labelColor),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'PHONE: $displayPhone • SITE: ${firstQuote.clientLocation}',
                          style: const TextStyle(fontSize: 11, color: Colors.blueGrey, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                child: Text(
                  '${versions.length} PERMANENT VERSION SNAPSHOTS AVAILABLE',
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF0284C7)),
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: ListView.builder(
                  itemCount: versions.length,
                  itemBuilder: (context, idx) {
                    final q = versions[idx];
                    final versionNum = QuotationVersionHelper.extractVersionNumber(q.unitNumber);
                    final areaTotal = q.items.where((it) => !it.isHidden).fold(0.0, (s, i) => s + CalculatorUtils.getNormalizedAreaSqFt(i));

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(6)),
                                child: Text('VERSION V$versionNum', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '₹${CalculatorUtils.formatIndianCurrency(q.totalAmount)}',
                                  style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.resultGreen, fontSize: 15),
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Text('ID: ${ClientService.normalizeUnitNumber(q.unitNumber)}', style: const TextStyle(fontSize: 10, color: Colors.black54, fontWeight: FontWeight.bold)),
                            Text('DATE: ${q.date}', style: const TextStyle(fontSize: 10, color: Colors.black45)),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                _buildMiniBadge(Icons.straighten, '${q.items.length} ITEMS (${areaTotal.toStringAsFixed(2)} m²)', Colors.blue),
                                _buildMiniBadge(Icons.payments, '${q.payments.length} PAID', Colors.orange),
                              ],
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF0284C7)),
                        onTap: () {
                          Navigator.pop(ctx);
                          ProjectEditController.instance.requestEdit(q.id.toString());
                          context.read<NavigationProvider>().setTab(2);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SITE FOLDERS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Colors.white)),
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, color: Colors.white),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        color: AppColors.border,
        child: FutureBuilder<List<Quotation>>(
          future: DatabaseService.instance.getQuotations(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator(color: AppColors.border));
            }
            final items = snapshot.data ?? [];
            if (items.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  Center(child: Text('No projects saved yet.', style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold))),
                ],
              );
            }

            final grouped = QuotationVersionHelper.groupByClient(items);
            final clientKeys = grouped.keys.toList();

            return ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: clientKeys.length,
              itemBuilder: (context, index) {
                final key = clientKeys[index];
                final versions = grouped[key]!;
                final latest = versions.first;

                final displayName = latest.clientName.trim().isNotEmpty ? latest.clientName.toUpperCase() : 'SITE DRAFT';
                final displayPhone = latest.clientPhone.isNotEmpty ? latest.clientPhone : 'No Phone';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: AppStyles.neumorphicDecoration(color: Colors.white, hasThickBorder: true),
                  child: Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.labelColor, fontSize: 13.5, letterSpacing: 0.5))),
                          const SizedBox(width: 6),
                          Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text('₹${CalculatorUtils.formatIndianCurrency(latest.totalAmount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.resultGreen, fontSize: 15)))),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('PHONE: $displayPhone • SITE: ${latest.clientLocation}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Colors.blueGrey, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _buildMiniBadge(Icons.history, '${versions.length} ${versions.length == 1 ? 'VERSION' : 'VERSIONS'} (LATEST V${QuotationVersionHelper.extractVersionNumber(latest.unitNumber)})', Colors.indigo),
                            ],
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.black45),
                      onTap: () => _showVersionHistoryModal(context, key, versions),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMiniBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }
}
