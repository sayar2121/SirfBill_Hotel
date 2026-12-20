part of 'pdf_a5_generator.dart';

pw.Widget _buildHeader({
  required String shopName,
  required String tagline,
  required String address,
  required String phone,
  required String email,
  required String shopGstNo,
  String cinNumber = '',
  String drugLicence = '',
  required String invoiceNumber,
  required String customerName,
  String? customerPhone,
  String? customerLocation,
  String? customerGstNo,
  String? doctorName,
  DateTime? billingDate,
  pw.ImageProvider? logoImage,
  required PdfColor primaryGreen,
}) {
  final displayCin = cinNumber.isNotEmpty ? cinNumber : drugLicence;
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (logoImage != null)
            pw.Container(
              width: 40,
              height: 40,
              child: pw.Image(logoImage),
            ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  shopName,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),
                if (tagline.isNotEmpty)
                  pw.Text(
                    tagline,
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.grey700,
                    ),
                  ),
                pw.SizedBox(height: 2),
                pw.Text(
                  address,
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  'Phone: $phone',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  'Email: $email',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  'GSTIN: $shopGstNo',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (displayCin.isNotEmpty)
                  pw.Text(
                    'CIN: $displayCin',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'TAX INVOICE',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Invoice No: $invoiceNumber',
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Date: ${billingDate != null ? DateFormat('dd-MM-yyyy HH:mm').format(billingDate) : DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],
          ),
        ],
      ),
      pw.SizedBox(height: 4),
      pw.Divider(color: primaryGreen, thickness: 1),
      pw.SizedBox(height: 2),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Billed To:',
                style:
                    const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
              ),
              pw.Text(
                customerName,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (customerPhone != null && customerPhone.isNotEmpty)
                pw.Text(
                  'Phone: $customerPhone',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              if (customerLocation != null && customerLocation.isNotEmpty)
                pw.Text(
                  'Location: $customerLocation',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              if (customerGstNo != null && customerGstNo.isNotEmpty)
                pw.Text(
                  'GSTIN: $customerGstNo',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    ],
  );
}
