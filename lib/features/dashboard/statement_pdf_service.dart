import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../models/statement_report.dart';
import '../../utils/app_text.dart';
import '../../utils/money_format.dart';

class StatementPdfService {
  const StatementPdfService();

  Future<void> openStatementPdf({
    required String profileName,
    required DateTime from,
    required DateTime to,
    required StatementSummary summary,
    required List<StatementItem> items,
    bool english = false,
  }) async {
    final bytes = await buildStatementPdf(
      profileName: profileName,
      from: from,
      to: to,
      summary: summary,
      items: items,
      english: english,
    );

    await Printing.layoutPdf(
      name: _fileName(from, to, AppText(english)),
      onLayout: (_) async => bytes,
    );
  }

  Future<Uint8List> buildStatementPdf({
    required String profileName,
    required DateTime from,
    required DateTime to,
    required StatementSummary summary,
    required List<StatementItem> items,
    bool english = false,
  }) async {
    final text = AppText(english);
    final pdf = pw.Document(title: text.accountStatementTitle);
    final baseColor = PdfColor.fromHex('#9B0FC9');
    final payableDueItems = items
        .where((item) => item.section == StatementItemSection.payableDue)
        .toList();
    final receivableDueItems = items
        .where((item) => item.section == StatementItemSection.receivableDue)
        .toList();
    final movementItems = items
        .where((item) => item.section == StatementItemSection.movement)
        .toList();
    final saleItems = items.where((item) => item.isSale).toList();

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
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(16),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          text.accountStatementTitle,
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: baseColor,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          '${text.profile}: $profileName',
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.grey100,
                        borderRadius: pw.BorderRadius.circular(12),
                      ),
                      child: pw.Text(
                        english
                            ? 'From ${_fmtDate(from)} to ${_fmtDate(to)}'
                            : 'Del ${_fmtDate(from)} al ${_fmtDate(to)}',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 16),
                pw.Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _summaryCard(
                      text.sales,
                      _fmtMoney(summary.totalSales),
                      baseColor,
                    ),
                    _summaryCard(
                      text.cashSales,
                      _fmtMoney(summary.cashSales),
                      PdfColors.green700,
                    ),
                    _summaryCard(
                      text.creditSales,
                      _fmtMoney(summary.creditSales),
                      PdfColors.orange700,
                    ),
                    _summaryCard(
                      text.income,
                      _fmtMoney(summary.totalIncome),
                      PdfColors.green700,
                    ),
                    _summaryCard(
                      text.expenses,
                      _fmtMoney(summary.totalExpense),
                      PdfColors.red700,
                    ),
                    _summaryCard(
                      text.net,
                      _fmtMoney(summary.netResult),
                      summary.netResult >= 0
                          ? PdfColors.teal700
                          : PdfColors.red700,
                    ),
                    _summaryCard(
                      text.periodSavings,
                      _fmtMoney(summary.savingContributions),
                      PdfColors.blue700,
                    ),
                    _summaryCard(
                      text.receivedPayments,
                      _fmtMoney(summary.debtPaymentsReceived),
                      PdfColors.green700,
                    ),
                    _summaryCard(
                      text.paymentsMade,
                      _fmtMoney(summary.payablePaymentsMade),
                      PdfColors.orange700,
                    ),
                    _summaryCard(
                      text.receivablePeriod,
                      _fmtMoney(summary.receivableDueInPeriod),
                      PdfColors.teal700,
                    ),
                    _summaryCard(
                      text.payablePeriod,
                      _fmtMoney(summary.payableDueInPeriod),
                      PdfColors.deepOrange700,
                    ),
                    _summaryCard(
                      text.currentReceivable,
                      _fmtMoney(summary.currentReceivablePending),
                      PdfColors.green700,
                    ),
                    _summaryCard(
                      text.currentPayable,
                      _fmtMoney(summary.currentPayablePending),
                      PdfColors.red700,
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          _sectionTable(
            text: text,
            title: text.salesDetailReport,
            emptyLabel: text.noSales,
            items: saleItems,
          ),
          pw.SizedBox(height: 18),
          _sectionTable(
            text: text,
            title: text.payableDueSection,
            emptyLabel: text.noPayableDue,
            items: payableDueItems,
          ),
          pw.SizedBox(height: 18),
          _sectionTable(
            text: text,
            title: text.receivableDueSection,
            emptyLabel: text.noReceivableDue,
            items: receivableDueItems,
          ),
          pw.SizedBox(height: 18),
          _sectionTable(
            text: text,
            title: text.periodMovements,
            emptyLabel: text.noMovements,
            items: movementItems,
          ),
          pw.SizedBox(height: 18),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              '${text.totalRecords}: ${summary.movementCount}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _summaryCard(String title, String value, PdfColor color) {
    return pw.Container(
      width: 120,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _sectionTable({
    required AppText text,
    required String title,
    required String emptyLabel,
    required List<StatementItem> items,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        if (items.isEmpty)
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Text(emptyLabel),
          )
        else
          pw.TableHelper.fromTextArray(
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9,
            ),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignment: pw.Alignment.centerLeft,
            headerAlignment: pw.Alignment.centerLeft,
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2),
              1: const pw.FlexColumnWidth(1.4),
              2: const pw.FlexColumnWidth(2.0),
              3: const pw.FlexColumnWidth(1.6),
              4: const pw.FlexColumnWidth(1.1),
            },
            headers: [
              text.date,
              text.type,
              text.concept,
              text.person,
              text.amount,
            ],
            data: items
                .map(
                  (item) => [
                    _fmtDate(item.date),
                    item.typeLabel,
                    item.note != null && item.note!.trim().isNotEmpty
                        ? '${item.concept}\n${item.note}'
                        : item.concept,
                    item.person,
                    _fmtMoney(item.amount),
                  ],
                )
                .toList(),
          ),
      ],
    );
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fileName(DateTime from, DateTime to, AppText text) {
    return '${text.statementFilePrefix} ${_filePeriod(from, to, text)}.pdf';
  }

  String _filePeriod(DateTime from, DateTime to, AppText text) {
    final fromIso =
        '${from.year}-${from.month.toString().padLeft(2, '0')}-${from.day.toString().padLeft(2, '0')}';
    final toIso =
        '${to.year}-${to.month.toString().padLeft(2, '0')}-${to.day.toString().padLeft(2, '0')}';
    return '$fromIso ${text.periodConnector()} $toIso';
  }
}
