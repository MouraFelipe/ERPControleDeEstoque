import 'package:flutter/services.dart';
import 'package:flutter_application_1/pages/reports/report_data.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportExports {
  static Future<void> copyReport({
    required String title,
    required List<Map<String, dynamic>> rows,
    required DateFormat dateFormat,
    required DateFormat dateTimeFormat,
  }) async {
    final buffer = StringBuffer()
      ..writeln(title)
      ..writeln('Gerado em: ${dateTimeFormat.format(DateTime.now())}')
      ..writeln('Registros: ${rows.length}')
      ..writeln('---');

    for (final row in rows) {
      for (final entry in row.entries) {
        buffer.writeln(
          '${ReportData.displayKey(entry.key)}: ${ReportData.displayValue(
            entry.value,
            dateFormat: dateFormat,
            dateTimeFormat: dateTimeFormat,
          )}',
        );
      }
      buffer.writeln('---');
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
  }

  static Future<void> copyCsv({
    required List<Map<String, dynamic>> rows,
    required List<String> columns,
    required DateFormat dateFormat,
    required DateFormat dateTimeFormat,
  }) async {
    final lines = [
      columns.map(ReportData.displayKey).join(','),
      ...rows.map(
        (row) => columns
            .map((key) {
              final value = ReportData.displayValue(
                row[key],
                dateFormat: dateFormat,
                dateTimeFormat: dateTimeFormat,
              );
              return '"${value.replaceAll('"', '""')}"';
            })
            .join(','),
      ),
    ];

    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
  }

  static Future<void> sharePdf({
    required String title,
    required List<Map<String, dynamic>> rows,
    required List<String> columns,
    required DateFormat dateFormat,
    required DateFormat dateTimeFormat,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      title.toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#101C31'),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Gerado em ${dateTimeFormat.format(DateTime.now())}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
                pw.Text(
                  '${rows.length} registros',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#10B981'),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 18),
            pw.TableHelper.fromTextArray(
              headers: columns.map(ReportData.displayKey).toList(),
              data: rows
                  .map(
                    (row) => columns
                        .map(
                          (key) => ReportData.displayValue(
                            row[key],
                            dateFormat: dateFormat,
                            dateTimeFormat: dateTimeFormat,
                          ),
                        )
                        .toList(),
                  )
                  .toList(),
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF101C31),
              ),
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellAlignment: pw.Alignment.centerLeft,
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 6,
              ),
            ),
          ];
        },
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${title.replaceAll(' ', '_').toLowerCase()}.pdf',
    );
  }
}
