import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class PdfPreviewOfflineCard extends StatelessWidget {
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onRetry;

  const PdfPreviewOfflineCard({
    super.key,
    required this.onShare,
    required this.onSave,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.picture_as_pdf, size: 52, color: AppColors.border),
            const SizedBox(height: 12),
            const Text('PDF Ready for Print / Download', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 6),
            const Text(
              'Offline preview raster is unavailable; use direct print/save below.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(onPressed: onShare, icon: const Icon(Icons.share), label: const Text('Share / Download PDF')),
                OutlinedButton.icon(onPressed: onSave, icon: const Icon(Icons.save_alt), label: const Text('Save PDF')),
                TextButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
