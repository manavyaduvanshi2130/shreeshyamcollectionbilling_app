import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../constants/app_constants.dart';
import '../models/bill.dart';
import '../utils/format_utils.dart';

class PdfService {
  static Future<void> generateAndPrintBill(Bill bill) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      shopName,
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text('Bagawas'),
                    pw.Text('$ownerName - Mobile: $ownerMobile'),
                    pw.SizedBox(height: 20),
                  ],
                ),
              ),

              // Bill Details
              pw.Text('Bill Details', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Customer: ${bill.customerName}'),
              pw.Text('Mobile: ${bill.customerMobile}'),
              pw.Text('Date: ${FormatUtils.formatDateTime(bill.createdAt)}'),
              pw.SizedBox(height: 20),

              // Products Table
              pw.Text('Products:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  // Header Row
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Product', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Rate', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  // Product Rows
                  ...bill.products.map((product) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(product.name),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(product.quantity.toString()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(FormatUtils.formatCurrency(product.rate)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(FormatUtils.formatCurrency(product.amount)),
                      ),
                    ],
                  )),
                ],
              ),

              pw.SizedBox(height: 20),

              // Totals
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Total Amount: ${FormatUtils.formatCurrency(bill.totalAmount)}'),
                    if (bill.discount > 0) ...[
                      pw.Text('Discount: ${FormatUtils.formatCurrency(bill.discount)}'),
                      pw.Text('Final Amount: ${FormatUtils.formatCurrency(bill.finalAmount)}'),
                    ],
                    pw.Text('Payment Method: ${bill.paymentMethod}'),
                  ],
                ),
              ),

              pw.SizedBox(height: 30),

              // Footer
              pw.Center(
                child: pw.Text('Thank you for your business!', style: pw.TextStyle(fontSize: 16)),
              ),
            ],
          );
        },
      ),
    );

    // Print the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> saveBillAsPdf(Bill bill, String filePath) async {
    final pdf = pw.Document();

    // Add the same content as above
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      shopName,
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text('Bagawas'),
                    pw.Text('$ownerName - Mobile: $ownerMobile'),
                    pw.SizedBox(height: 20),
                  ],
                ),
              ),

              // Bill Details
              pw.Text('Bill Details', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Customer: ${bill.customerName}'),
              pw.Text('Mobile: ${bill.customerMobile}'),
              pw.Text('Date: ${FormatUtils.formatDateTime(bill.createdAt)}'),
              pw.SizedBox(height: 20),

              // Products Table
              pw.Text('Products:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  // Header Row
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Product', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Rate', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  // Product Rows
                  ...bill.products.map((product) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(product.name),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(product.quantity.toString()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(FormatUtils.formatCurrency(product.rate)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(FormatUtils.formatCurrency(product.amount)),
                      ),
                    ],
                  )),
                ],
              ),

              pw.SizedBox(height: 20),

              // Totals
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Total Amount: ${FormatUtils.formatCurrency(bill.totalAmount)}'),
                    if (bill.discount > 0) ...[
                      pw.Text('Discount: ${FormatUtils.formatCurrency(bill.discount)}'),
                      pw.Text('Final Amount: ${FormatUtils.formatCurrency(bill.finalAmount)}'),
                    ],
                    pw.Text('Payment Method: ${bill.paymentMethod}'),
                  ],
                ),
              ),

              pw.SizedBox(height: 30),

              // Footer
              pw.Center(
                child: pw.Text('Thank you for your business!', style: pw.TextStyle(fontSize: 16)),
              ),
            ],
          );
        },
      ),
    );

    // Save the PDF to file
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());
  }
}
