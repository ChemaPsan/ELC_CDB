import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/statement_report.dart';
import '../../utils/app_text.dart';
import '../../utils/money_format.dart';

class StatementExcelService {
  const StatementExcelService();

  Future<void> shareStatementExcel({
    required String profileName,
    required DateTime from,
    required DateTime to,
    required StatementSummary summary,
    required List<StatementItem> items,
    bool english = false,
  }) async {
    final bytes = await buildStatementExcel(
      profileName: profileName,
      from: from,
      to: to,
      summary: summary,
      items: items,
      english: english,
    );

    final text = AppText(english);
    final fileName = _fileName(from, to, text);

    await SharePlus.instance.share(
      ShareParams(
        title: text.accountStatementTitle,
        subject: '${text.accountStatementFor} $profileName',
        text:
            '${text.accountStatementFrom} ${_fmtDate(from)} ${text.periodConnector()} ${_fmtDate(to)}.',
        files: [
          XFile.fromData(
            bytes,
            mimeType:
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        fileNameOverrides: [fileName],
      ),
    );
  }

  Future<Uint8List> buildStatementExcel({
    required String profileName,
    required DateTime from,
    required DateTime to,
    required StatementSummary summary,
    required List<StatementItem> items,
    bool english = false,
  }) async {
    final text = AppText(english);
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();

    if (defaultSheet != null && defaultSheet != text.summary) {
      excel.rename(defaultSheet, text.summary);
    }

    final summarySheet = excel[text.summary];
    final movementsSheet = excel[text.periodMovements];
    final salesSheet = excel[text.salesDetailReport];
    final payableSheet = excel[text.payable];
    final receivableSheet = excel[text.receivable];
    excel.setDefaultSheet(text.summary);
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

    _buildSummarySheet(
      sheet: summarySheet,
      profileName: profileName,
      from: from,
      to: to,
      summary: summary,
      text: text,
    );

    _buildMovementsSheet(
      sheet: movementsSheet,
      items: movementItems,
      text: text,
    );
    _buildMovementsSheet(
      sheet: salesSheet,
      items: saleItems,
      emptyLabel: text.noSales,
      text: text,
    );
    _buildMovementsSheet(
      sheet: payableSheet,
      items: payableDueItems,
      emptyLabel: text.noPayableDue,
      text: text,
    );
    _buildMovementsSheet(
      sheet: receivableSheet,
      items: receivableDueItems,
      emptyLabel: text.noReceivableDue,
      text: text,
    );

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError(text.couldNotGenerateExcel);
    }

    return Uint8List.fromList(bytes);
  }

  void _buildSummarySheet({
    required Sheet sheet,
    required String profileName,
    required DateTime from,
    required DateTime to,
    required StatementSummary summary,
    required AppText text,
  }) {
    sheet.setColumnWidth(0, 28);
    sheet.setColumnWidth(1, 18);

    sheet.appendRow([TextCellValue(text.accountStatementTitle)]);
    sheet.appendRow([TextCellValue(text.profile), TextCellValue(profileName)]);
    sheet.appendRow([
      TextCellValue(text.period),
      TextCellValue(
        text.english
            ? '${_fmtDate(from)} to ${_fmtDate(to)}'
            : '${_fmtDate(from)} al ${_fmtDate(to)}',
      ),
    ]);
    sheet.appendRow([TextCellValue(''), TextCellValue('')]);
    sheet.appendRow([TextCellValue(text.indicator), TextCellValue(text.value)]);

    final rows = <List<CellValue>>[
      [TextCellValue(text.sales), TextCellValue(_fmtMoney(summary.totalSales))],
      [
        TextCellValue(text.cashSales),
        TextCellValue(_fmtMoney(summary.cashSales)),
      ],
      [
        TextCellValue(text.creditSales),
        TextCellValue(_fmtMoney(summary.creditSales)),
      ],
      [
        TextCellValue(text.income),
        TextCellValue(_fmtMoney(summary.totalIncome)),
      ],
      [
        TextCellValue(text.expenses),
        TextCellValue(_fmtMoney(summary.totalExpense)),
      ],
      [TextCellValue(text.net), TextCellValue(_fmtMoney(summary.netResult))],
      [
        TextCellValue(text.periodSavings),
        TextCellValue(_fmtMoney(summary.savingContributions)),
      ],
      [
        TextCellValue(text.receivedPayments),
        TextCellValue(_fmtMoney(summary.debtPaymentsReceived)),
      ],
      [
        TextCellValue(text.paymentsMade),
        TextCellValue(_fmtMoney(summary.payablePaymentsMade)),
      ],
      [
        TextCellValue(text.receivablePeriod),
        TextCellValue(_fmtMoney(summary.receivableDueInPeriod)),
      ],
      [
        TextCellValue(text.payablePeriod),
        TextCellValue(_fmtMoney(summary.payableDueInPeriod)),
      ],
      [
        TextCellValue(text.currentReceivable),
        TextCellValue(_fmtMoney(summary.currentReceivablePending)),
      ],
      [
        TextCellValue(text.currentPayable),
        TextCellValue(_fmtMoney(summary.currentPayablePending)),
      ],
      [TextCellValue(text.totalRecords), IntCellValue(summary.movementCount)],
    ];

    for (final row in rows) {
      sheet.appendRow(row);
    }
  }

  void _buildMovementsSheet({
    required Sheet sheet,
    required List<StatementItem> items,
    required AppText text,
    String? emptyLabel,
  }) {
    sheet.setColumnWidth(0, 14);
    sheet.setColumnWidth(1, 20);
    sheet.setColumnWidth(2, 28);
    sheet.setColumnWidth(3, 22);
    sheet.setColumnWidth(4, 24);
    sheet.setColumnWidth(5, 16);
    sheet.setColumnWidth(6, 14);

    sheet.appendRow([
      TextCellValue(text.date),
      TextCellValue(text.type),
      TextCellValue(text.concept),
      TextCellValue(text.person),
      TextCellValue(text.note),
      TextCellValue(text.direction),
      TextCellValue(text.amount),
    ]);

    if (items.isEmpty) {
      sheet.appendRow([
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(emptyLabel ?? text.noMovements),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      return;
    }

    for (final item in items) {
      sheet.appendRow([
        TextCellValue(_fmtDate(item.date)),
        TextCellValue(item.typeLabel),
        TextCellValue(item.concept),
        TextCellValue(item.person),
        TextCellValue(item.note?.trim() ?? ''),
        TextCellValue(_directionLabel(item.direction, text)),
        TextCellValue(_fmtMoney(item.amount)),
      ]);
    }
  }

  String _directionLabel(StatementItemDirection direction, AppText text) {
    switch (direction) {
      case StatementItemDirection.income:
        return text.income;
      case StatementItemDirection.expense:
        return text.expenses;
      case StatementItemDirection.transfer:
        return text.transfer;
    }
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fileName(DateTime from, DateTime to, AppText text) {
    return '${text.statementFilePrefix} ${_filePeriod(from, to, text)}.xlsx';
  }

  String _filePeriod(DateTime from, DateTime to, AppText text) {
    final fromIso =
        '${from.year}-${from.month.toString().padLeft(2, '0')}-${from.day.toString().padLeft(2, '0')}';
    final toIso =
        '${to.year}-${to.month.toString().padLeft(2, '0')}-${to.day.toString().padLeft(2, '0')}';
    return '$fromIso ${text.periodConnector()} $toIso';
  }
}
