import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'format_utils.dart';

part 'pdf_a4_header.dart';
part 'pdf_a4_items_table.dart';
part 'pdf_a4_footer.dart';

class PdfA4Generator {
  static Future<Uint8List> generateA4Bill({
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
    required String landline,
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
    pw.ThemeData? theme,
  }) async {
    final pdf = pw.Document(theme: theme);
    String format =
        'A4'; // Hardcode format so ternary logic still evaluates cleanly
    final displayCin = cinNumber.isNotEmpty ? cinNumber : drugLicence;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        header: (_) => _buildInvoiceHeader(
          format: format,
          logoImage: logoImage,
          primaryGreen: primaryGreen,
          shopName: shopName,
          tagline: tagline,
          address: address,
          phone: phone,
          landline: landline,
          email: email,
          shopGstNo: shopGstNo,
          displayCin: displayCin,
          invoiceNumber: invoiceNumber,
          billingDate: billingDate,
          customerName: customerName,
          customerPhone: customerPhone,
          customerLocation: customerLocation,
          customerGstNo: customerGstNo,
        ),
        build: (_) => [
          _buildInvoiceItemsTable(
            items: items,
            primaryGreen: primaryGreen,
            format: format,
          ),
          pw.SizedBox(height: 10),
          _buildInvoiceFooter(
            format: format,
            primaryGreen: primaryGreen,
            bankName: bankName,
            branchName: branchName,
            acHolder: acHolder,
            acNumber: acNumber,
            ifsc: ifsc,
            upiId: upiId,
            shopName: shopName,
            roundedTotal: roundedTotal,
            invoiceNumber: invoiceNumber,
            qrImage: qrImage,
            tax: tax,
            subtotal: subtotal,
            discount: discount,
            paymentMethod: paymentMethod,
            grandTotal: grandTotal,
            roundOff: roundOff,
            term1: term1,
            term2: term2,
            term3: term3,
          ),
        ],
      ),
    );

    return pdf.save();
  }
}
