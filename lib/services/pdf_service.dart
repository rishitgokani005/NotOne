import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';

class PdfService {
  static Future<void> generateAndShareGroupReport(SharedGroup group) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('NotOne - Group Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.Text(group.name, style: pw.TextStyle(fontSize: 18)),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text('Summary', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          pw.TableHelper.fromTextArray(
            headers: ['Member', 'Status', 'Balance'],
            data: group.members.map((m) => [
              m.name,
              m.balance >= 0 ? 'Gets Back' : 'Owes',
              'INR ${m.balance.abs().toStringAsFixed(2)}',
            ]).toList(),
          ),
          pw.SizedBox(height: 30),
          pw.Text('Expenses History', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          pw.ListView.builder(
            itemCount: group.expenses.length,
            itemBuilder: (context, index) {
              final exp = group.expenses[index];
              return pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(exp.description, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('Paid by ${exp.paidBy} on ${exp.timestamp.toString().split(' ')[0]}'),
                      ],
                    ),
                    pw.Text('INR ${exp.totalAmount.toStringAsFixed(2)}'),
                  ],
                ),
              );
            },
          ),
          pw.Watermark(
            child: pw.Text('NOTONE - SPLIT BETTER', style: pw.TextStyle(color: PdfColors.grey300, fontSize: 40)),
          ),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/NotOne_${group.name}_Report.pdf");
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([XFile(file.path)], text: 'Check out the expense report for ${group.name}');
  }
}
