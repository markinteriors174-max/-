import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/quotation.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../services/customer_sync_service.dart';
import '../services/pdf_service.dart';
import 'finished_sites/finished_site_card.dart';

class FinishedSitesScreen extends StatefulWidget {
  const FinishedSitesScreen({super.key});

  @override
  State<FinishedSitesScreen> createState() => _FinishedSitesScreenState();
}

class _FinishedSitesScreenState extends State<FinishedSitesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Quotation> _finishedQuotations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFinishedSites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFinishedSites() async {
    setState(() => _isLoading = true);
    final data = await DatabaseService.instance.getQuotations(
      query: _searchController.text.trim(),
    );
    setState(() {
      _finishedQuotations = data.where((q) => q.isFinished && !q.isDeleted).toList();
      _isLoading = false;
    });
  }

  Future<void> _restoreToActive(Quotation quotation) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Site to Active?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Restore ${quotation.clientName} (${quotation.unitNumber}) back to Active Site Folders?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0284C7), foregroundColor: Colors.white),
            icon: const Icon(Icons.restore, size: 16),
            label: const Text('RESTORE'),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final updated = quotation.copyWith(
        isFinished: false,
        projectStatus: 'Planning',
      );
      await DatabaseService.instance.updateQuotation(updated);
      try {
        await CustomerSyncService.instance.saveQuotationToCloud(updated);
      } catch (e) {
        debugPrint('Error syncing restored site to cloud: $e');
      }
      _loadFinishedSites();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ ${quotation.clientName} restored to Active Site Folders.'),
            backgroundColor: const Color(0xFF0284C7),
          ),
        );
      }
    }
  }

  Future<void> _viewPdf(Quotation q) async {
    try {
      final pdfBytes = await PdfService.generateQuotation(
        clientName: q.clientName,
        clientLocation: q.clientLocation,
        clientPhone: q.clientPhone,
        unitNumber: q.unitNumber,
        items: q.items,
        materials: q.materials,
        payments: q.payments,
        totalAmount: q.totalAmount,
        paidAmount: q.paidAmount,
        balanceAmount: q.balanceAmount,
      );
      await Printing.sharePdf(bytes: pdfBytes, filename: '${q.unitNumber}_Finished_Quotation.pdf');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('FINISHED SITES', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 16)),
          ],
        ),
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadFinishedSites(),
              decoration: AppStyles.inputDecoration('Search Finished Sites (Name/Unit)').copyWith(
                prefixIcon: const Icon(Icons.search, color: AppColors.border),
                fillColor: Colors.white,
                filled: true,
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _finishedQuotations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade300),
                            const SizedBox(height: 12),
                            const Text(
                              'No Finished Sites Found',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.border),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Marked sites will move here when finished.',
                              style: TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        itemCount: _finishedQuotations.length,
                        itemBuilder: (context, index) {
                          final q = _finishedQuotations[index];
                          return FinishedSiteCard(
                            quotation: q,
                            onPdfView: () => _viewPdf(q),
                            onRestore: () => _restoreToActive(q),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
