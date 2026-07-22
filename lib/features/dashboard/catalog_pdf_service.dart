import 'dart:typed_data';
import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../models/catalog_item_record.dart';
import '../../utils/app_text.dart';
import '../../utils/money_format.dart';

class CatalogPdfService {
  const CatalogPdfService();

  Future<void> openCatalogPdf({
    required String profileName,
    required List<CatalogItemRecord> items,
    bool english = false,
  }) async {
    final bytes = await buildCatalogPdf(
      profileName: profileName,
      items: items,
      english: english,
    );

    await Printing.layoutPdf(
      name: _fileName(AppText(english)),
      onLayout: (_) async => bytes,
    );
  }

  Future<Uint8List> buildCatalogPdf({
    required String profileName,
    required List<CatalogItemRecord> items,
    bool english = false,
  }) async {
    final text = AppText(english);
    final pdf = pw.Document(title: text.catalogPdfTitle);
    final baseColor = PdfColor.fromHex('#9B0FC9');
    final activeItems = items.where((item) => item.isActive).toList();

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          margin: const pw.EdgeInsets.all(28),
          theme: pw.ThemeData.withFont(
            base: await PdfGoogleFonts.notoSansRegular(),
            bold: await PdfGoogleFonts.notoSansBold(),
          ),
        ),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(16),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  text.catalogPdfTitle,
                  style: pw.TextStyle(
                    color: baseColor,
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  '${text.profile}: $profileName',
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.SizedBox(height: 12),
                pw.Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _summaryCard(text.catalogActiveItems, activeItems.length),
                    _summaryCard(
                      text.catalogProducts,
                      activeItems
                          .where((item) => item.type == CatalogItemType.product)
                          .length,
                    ),
                    _summaryCard(
                      text.catalogServices,
                      activeItems
                          .where((item) => item.type == CatalogItemType.service)
                          .length,
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          if (activeItems.isEmpty)
            pw.Text(text.catalogNoActiveItems)
          else
            ...activeItems.map((item) => _catalogRow(text, item, baseColor)),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _summaryCard(String label, int value) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
          pw.SizedBox(height: 4),
          pw.Text(
            value.toString(),
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  pw.Widget _catalogRow(
    AppText text,
    CatalogItemRecord item,
    PdfColor baseColor,
  ) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _itemImage(item, baseColor),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  item.name,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  _typeLabel(text, item.type),
                  style: const pw.TextStyle(fontSize: 9),
                ),
                if (item.description.isNotEmpty) ...[
                  pw.SizedBox(height: 6),
                  pw.Text(
                    item.description,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
                if (item.unit.isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    '${text.catalogUnit}: ${item.unit}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ],
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Text(
            cdbFormatMoney(item.price),
            style: pw.TextStyle(
              color: baseColor,
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _itemImage(CatalogItemRecord item, PdfColor baseColor) {
    final imagePath = item.imagePath;
    if (imagePath != null && imagePath.isNotEmpty) {
      final file = File(imagePath);
      if (file.existsSync()) {
        return pw.ClipRRect(
          horizontalRadius: 10,
          verticalRadius: 10,
          child: pw.Image(
            pw.MemoryImage(file.readAsBytesSync()),
            width: 54,
            height: 54,
            fit: pw.BoxFit.cover,
          ),
        );
      }
    }

    return pw.Container(
      width: 54,
      height: 54,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Text(
        item.type == CatalogItemType.product ? 'P' : 'S',
        style: pw.TextStyle(color: baseColor, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  String _typeLabel(AppText text, CatalogItemType type) {
    return switch (type) {
      CatalogItemType.product => text.catalogProduct,
      CatalogItemType.service => text.catalogService,
    };
  }

  String _fileName(AppText text) {
    final date = DateTime.now();
    final stamp =
        '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
    return '${text.catalogFilePrefix} $stamp.pdf';
  }
}
