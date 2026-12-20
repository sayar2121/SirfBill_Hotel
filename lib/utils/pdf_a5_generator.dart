import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'format_utils.dart';

part 'pdf_a5_header.dart';
part 'pdf_a5_table.dart';
part 'pdf_a5_totals.dart';
part 'pdf_a5_terms.dart';

class PdfA5Generator {
  static double _parseDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  static Future<Uint8List> generateA5Bill({
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double discount,
    required double tax,
    required double grandTotal,
    required double roundedTotal,
    required double roundOff,
    required String invoiceNumber,
    required String customerName,
    String? customerPhone,
    String? customerLocation,
    String? paymentMethod,
    String? doctorName,
    String? customerGstNo,
    required String shopName,
    required String tagline,
    required String address,
    required String phone,
    required String email,
    required String shopGstNo,
    String cinNumber = '',
    String drugLicence = '',
    required String bankName,
    required String branchName,
    required String acHolder,
    required String acNumber,
    required String ifsc,
    String upiId = '',
    required String term1,
    required String term2,
    required String term3,
    pw.ImageProvider? logoImage,
    pw.ImageProvider? qrImage,
    DateTime? billingDate,
    required PdfColor primaryGreen,
    required PdfColor secondaryGreen,
    pw.ThemeData? theme,
  }) async {
    final pdf = pw.Document(theme: theme);

    int itemsPerPage = 10;
    int numPages = (items.length / itemsPerPage).ceil();
    if (numPages == 0) numPages = 1;

    for (int i = 0; i < numPages; i++) {
      int start = i * itemsPerPage;
      int end = start + itemsPerPage;
      if (end > items.length) end = items.length;
      List<dynamic> chunk = items.sublist(start, end);
      bool isLastPage = (i == numPages - 1);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a5.landscape,
          margin: const pw.EdgeInsets.all(8),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildHeader(
                  shopName: shopName,
                  tagline: tagline,
                  address: address,
                  phone: phone,
                  email: email,
                  shopGstNo: shopGstNo,
                  cinNumber: cinNumber,
                  drugLicence: drugLicence,
                  invoiceNumber: invoiceNumber,
                  customerName: customerName,
                  customerPhone: customerPhone,
                  customerLocation: customerLocation,
                  customerGstNo: customerGstNo,
                  doctorName: doctorName,
                  billingDate: billingDate,
                  logoImage: logoImage,
                  primaryGreen: primaryGreen,
                ),
                pw.SizedBox(height: 4),
                _buildTable(
                  chunk: chunk,
                  startIndex: start,
                  primaryGreen: primaryGreen,
                ),
                pw.Spacer(),
                if (isLastPage)
                  _buildTotals(
                    subtotal: subtotal,
                    discount: discount,
                    tax: tax,
                    grandTotal: grandTotal,
                    roundedTotal: roundedTotal,
                    roundOff: roundOff,
                    paymentMethod: paymentMethod,
                    qrImage: qrImage,
                    bankName: bankName,
                    branchName: branchName,
                    acHolder: acHolder,
                    acNumber: acNumber,
                    ifsc: ifsc,
                    upiId: upiId,
                    shopName: shopName,
                    invoiceNumber: invoiceNumber,
                    primaryGreen: primaryGreen,
                  ),
                if (!isLastPage)
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      i == 0
                          ? '* Continue to second page for total'
                          : '* Continue to next page',
                      style: pw.TextStyle(
                          fontSize: 8, fontStyle: pw.FontStyle.italic),
                    ),
                  ),
                pw.SizedBox(height: 4),
                _buildTermsAndSignature(
                  term1: term1,
                  term2: term2,
                  term3: term3,
                  shopName: shopName,
                  primaryGreen: primaryGreen,
                ),
              ],
            );
          },
        ),
      );
    }

    return pdf.save();
  }
}
