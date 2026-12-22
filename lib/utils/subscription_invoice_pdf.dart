import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/subscription_service.dart';

// --- Subscription GST Tax Invoice PDF Generator ---
class SubscriptionInvoicePdf {
  SubscriptionInvoicePdf._();

  static const PdfColor _emerald = PdfColor.fromInt(0xFF166534);
  static const PdfColor _slate = PdfColor.fromInt(0xFF0F172A);
  static const PdfColor _muted = PdfColor.fromInt(0xFF475569);
  static const PdfColor _border = PdfColor.fromInt(0xFFCBD5E1);
  static const PdfColor _softBg = PdfColor.fromInt(0xFFF0FDF4);

  /// Generates and opens/downloads the A4 GST Tax Invoice PDF.
  static Future<void> downloadOrPrint(
    SubscriptionInvoiceModel invoice, {
    Map<String, dynamic>? shopDetails,
  }) async {
    final logoData = await rootBundle.load('assets/iconn.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
    final signData = await rootBundle.load('assets/authorized_sign.png');
    final signImage = pw.MemoryImage(signData.buffer.asUint8List());
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    final dateFmt = DateFormat('dd MMM yyyy, hh:mm a');
    final purchasedStr = '${dateFmt.format(invoice.purchasedAtIst)} IST';
    final endsStr = '${dateFmt.format(invoice.endsAtIst)} IST';
    final taxable = invoice.baseAmount - invoice.discountAmount;

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(base: font, bold: fontBold),
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // --- Header ---
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          children: [
                            pw.Image(logoImage,
                                width: 72,
                                height: 72,
                                fit: pw.BoxFit.contain),
                            pw.SizedBox(width: 10),
                            pw.Text(
                              'SirfBill Pharma',
                              style: pw.TextStyle(
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                                color: _emerald,
                              ),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'Address: 1/30B, Chittaranjan Colony, Baghajatin Colony, Kolkata, West Bengal - 700032.',
                          style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                        ),
                        pw.Text(
                          'Contact Person: Debasish Baidya | Phone: +91 8100463128',
                          style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                        ),
                        pw.Text(
                          'Email: naiyooffice@gmail.com | Web: https://incorviafinance.com/',
                          style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                        ),
                        pw.Text(
                          'GSTIN: ${invoice.companyGstin}',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: _slate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 16),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'TAX INVOICE',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: _slate,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Invoice No: ${invoice.invoiceNo}',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: _emerald,
                        ),
                      ),
                      pw.Text(
                        'Date: $purchasedStr',
                        style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: pw.BoxDecoration(
                          color: _softBg,
                          border: pw.Border.all(color: _emerald),
                          borderRadius: pw.BorderRadius.circular(12),
                        ),
                        child: pw.Text(
                          'PAID',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: _emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 16),

              // --- Subscription Validity Strip ---
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: _softBg,
                  border: pw.Border.all(color: _border),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _kv('PLAN SUBSCRIBED', invoice.planName),
                    _kv('START DATE & TIME', purchasedStr),
                    _kv('END DATE & TIME', endsStr),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // --- Billed By / Billed To ---
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: _border),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'BILLED BY (SERVICE PROVIDER)',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: _emerald,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Incorvia Finance',
                            style: pw.TextStyle(
                                fontSize: 10.5,
                                fontWeight: pw.FontWeight.bold,
                                color: _slate),
                          ),
                          pw.Text('Platform: SirfBill Pharma',
                              style: const pw.TextStyle(fontSize: 8.5)),
                          pw.Text('GSTIN: ${invoice.companyGstin}',
                              style: const pw.TextStyle(fontSize: 8.5)),
                          pw.Text(
                              'Address: 1/30B, Chittaranjan Colony, Baghajatin Colony, Kolkata - 700032',
                              style: const pw.TextStyle(fontSize: 8.5)),
                          pw.Text(
                              'Phone: +91 6289171798 | Email: naiyooffice@gmail.com',
                              style: const pw.TextStyle(fontSize: 8.5)),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: _border),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'BILLED TO',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: _emerald,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            (shopDetails?['shop_name']
                                        ?.toString()
                                        .trim()
                                        .isNotEmpty ==
                                    true)
                                ? shopDetails!['shop_name'].toString().trim()
                                : 'SirfBill Pharma Subscriber',
                            style: pw.TextStyle(
                                fontSize: 10.5,
                                fontWeight: pw.FontWeight.bold,
                                color: _slate),
                          ),
                          if (shopDetails?['address']
                                  ?.toString()
                                  .trim()
                                  .isNotEmpty ==
                              true)
                            pw.Text(
                              'Address: ${shopDetails!['address'].toString().trim()}',
                              style: const pw.TextStyle(fontSize: 8.5),
                            ),
                          if (shopDetails?['phone']
                                  ?.toString()
                                  .trim()
                                  .isNotEmpty ==
                              true)
                            pw.Text(
                              'Phone: ${shopDetails!['phone'].toString().trim()}',
                              style: const pw.TextStyle(fontSize: 8.5),
                            ),
                          if (shopDetails?['email']
                                  ?.toString()
                                  .trim()
                                  .isNotEmpty ==
                              true)
                            pw.Text(
                              'Email: ${shopDetails!['email'].toString().trim()}',
                              style: const pw.TextStyle(fontSize: 8.5),
                            ),
                          if (shopDetails?['gst_number']
                                  ?.toString()
                                  .trim()
                                  .isNotEmpty ==
                              true)
                            pw.Text(
                              'GSTIN: ${shopDetails!['gst_number'].toString().trim()}',
                              style: const pw.TextStyle(fontSize: 8.5),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 14),

              // --- Service & GST Breakdown Table ---
              pw.Table(
                border: pw.TableBorder.all(color: _border),
                columnWidths: {
                  0: const pw.FlexColumnWidth(4),
                  1: const pw.FlexColumnWidth(1.2),
                  2: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: _emerald),
                    children: [
                      _th('SERVICE DESCRIPTION'),
                      _th('SAC'),
                      _th('AMOUNT (INR)', alignRight: true),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _td('${invoice.planName} — SaaS License\n'
                          'POS Billing, Inventory, Lab Tests & Patient CRM'),
                      _td('998313'),
                      _td('INR ${invoice.baseAmount.toStringAsFixed(2)}',
                          alignRight: true),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.SizedBox(
                  width: 220,
                  child: pw.Column(
                    children: [
                      if (invoice.discountAmount > 0)
                        _sumRow('Discount',
                            '- INR ${invoice.discountAmount.toStringAsFixed(2)}'),
                      _sumRow(
                          'Taxable Value', 'INR ${taxable.toStringAsFixed(2)}'),
                      _sumRow('CGST (9%)',
                          'INR ${invoice.cgstAmount.toStringAsFixed(2)}'),
                      _sumRow('SGST (9%)',
                          'INR ${invoice.sgstAmount.toStringAsFixed(2)}'),
                      pw.Divider(color: _border),
                      _sumRow(
                        'Total Paid (Incl. 18% GST)',
                        'INR ${invoice.totalAmount.toStringAsFixed(2)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 16),

              // --- Payment Settlement Details & Authorized Signatory ---
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: _border),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'PAYMENT SETTLEMENT DETAILS',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: _emerald,
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text('Gateway / Mode: ${invoice.paymentGateway}',
                              style: const pw.TextStyle(fontSize: 8.5)),
                          pw.Text('Transaction / UTR: ${invoice.paymentRef}',
                              style: const pw.TextStyle(fontSize: 8.5)),
                          pw.Text(
                              'Settlement Status: ${invoice.settlementStatus}',
                              style: const pw.TextStyle(fontSize: 8.5)),
                          pw.Text('Timestamp: $purchasedStr',
                              style: const pw.TextStyle(fontSize: 8.5)),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: _border),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Text(
                            'For Naiyo24 Private Limited',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: _slate,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Image(
                            signImage,
                            height: 36,
                            fit: pw.BoxFit.contain,
                          ),
                          pw.Divider(color: _border, height: 6),
                          pw.Text(
                            'Debasish Baidya',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: _slate,
                            ),
                          ),
                          pw.Text(
                            'Director / Authorized Signatory',
                            style: const pw.TextStyle(
                              fontSize: 7.5,
                              color: _muted,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: pw.BoxDecoration(
                              color: _softBg,
                              border: pw.Border.all(color: _emerald),
                              borderRadius: pw.BorderRadius.circular(4),
                            ),
                            child: pw.Text(
                              'Verified Official Digital Receipt',
                              style: pw.TextStyle(
                                fontSize: 7.5,
                                fontWeight: pw.FontWeight.bold,
                                color: _emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // --- Terms & Conditions ---
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: _softBg,
                  border: pw.Border.all(color: _emerald),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TERMS & CONDITIONS',
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _emerald,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '• Subscription fees once paid are non-refundable after license activation.',
                      style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: _slate),
                    ),
                    pw.Text(
                      '• The SaaS license is valid only for the subscribed duration and registered shop account.',
                      style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: _slate),
                    ),
                    pw.Text(
                      '• All disputes are subject to Kolkata, West Bengal jurisdiction.',
                      style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: _slate),
                    ),
                  ],
                ),
              ),
              pw.Spacer(),

              // --- Statutory Declaration & Footer ---
              pw.Divider(color: _border),
              pw.Center(
                child: pw.Text(
                  'This is an official computer-generated Tax Invoice and software entitlement challan issued by Naiyo24 Private Limited under GSTIN: ${invoice.companyGstin}.\n'
                  'Issued in accordance with the provisions of the Central Goods and Services Tax Act, 2017 and the Information Technology Act.',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'Developed By Naiyo24 Pvt. Ltd. Powered By Incorvia Finance.',
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: _emerald,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: '${invoice.invoiceNo}.pdf',
    );
  }

  static pw.Widget _kv(String label, String val) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: _emerald)),
        pw.SizedBox(height: 2),
        pw.Text(val,
            style: pw.TextStyle(
                fontSize: 9, fontWeight: pw.FontWeight.bold, color: _slate)),
      ],
    );
  }

  static pw.Widget _th(String text, {bool alignRight = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: 8.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
    );
  }

  static pw.Widget _td(String text, {bool alignRight = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: const pw.TextStyle(fontSize: 8.5, color: _slate),
      ),
    );
  }

  static pw.Widget _sumRow(String label, String val, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: bold ? 10 : 8.5,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      color: bold ? _emerald : _slate,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(val, style: style),
        ],
      ),
    );
  }
}
