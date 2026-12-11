import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pdf_client_photo_loader.dart';
import 'pdf_image_models.dart';
import 'pdf_text_helper.dart';

class PdfClientPhotoWidgets {
  static pw.Widget? buildProfileThumbnail(pw.MemoryImage? image) {
    if (image == null) return null;
    return pw.Container(
      width: 44,
      height: 44,
      padding: const pw.EdgeInsets.all(2),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFD4AF37), width: 1.0),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 4,
        verticalRadius: 4,
        child: pw.Image(image, fit: pw.BoxFit.cover),
      ),
    );
  }

  static pw.Widget? buildSitePhotosSection(List<PdfClientPhotoItem> items, LoadedFonts fonts) {
    if (items.isEmpty) return null;
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 6),
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFFAFAFA),
        borderRadius: pw.BorderRadius.circular(4),
        border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('CLIENT SITE & ROOM PHOTOS', style: pw.TextStyle(font: fonts.bold, fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFFB45309))),
          pw.SizedBox(height: 4),
          pw.Row(
            children: items.map((item) => pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Container(
                      height: 48,
                      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, width: 0.5), borderRadius: pw.BorderRadius.circular(3)),
                      child: pw.Image(item.image, fit: pw.BoxFit.cover),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(PdfTextHelper.sanitizePdfText(item.caption, fonts: fonts), maxLines: 2, textAlign: pw.TextAlign.center, style: pw.TextStyle(font: fonts.regular, fontSize: 6)),
                  ],
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}
