part of 'pdf_a4_generator.dart';

pw.Widget _buildInvoiceHeader({
  required String format,
  required pw.ImageProvider? logoImage,
  required PdfColor primaryGreen,
  required String shopName,
  required String tagline,
  required String address,
  required String phone,
  required String landline,
  required String email,
  required String shopGstNo,
  required String displayCin,
  required String invoiceNumber,
  required DateTime? billingDate,
  required String customerName,
  required String? customerPhone,
  required String? customerLocation,
  required String? customerGstNo,
}) =>
    pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Header
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (logoImage != null)
              pw.Container(
                width: format == 'A4' ? 65 : 40,
                height: format == 'A4' ? 65 : 40,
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
                      fontSize: format == 'A4' ? 16 : 12,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  if (tagline.isNotEmpty)
                    pw.Text(
                      tagline,
                      style: pw.TextStyle(
                        fontSize: format == 'A4' ? 10 : 8,
                        color: PdfColors.grey700,
                      ),
                    ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    address,
                    style: pw.TextStyle(
                      fontSize: format == 'A4' ? 10 : 8,
                    ),
                  ),
                  pw.Text(
                    'Phone: $phone ${landline.isNotEmpty ? '| $landline' : ''}',
                    style: pw.TextStyle(
                      fontSize: format == 'A4' ? 10 : 8,
                    ),
                  ),
                  pw.Text(
                    'Email: $email',
                    style: pw.TextStyle(
                      fontSize: format == 'A4' ? 10 : 8,
                    ),
                  ),
                  pw.Text(
                    'GSTIN: $shopGstNo',
                    style: pw.TextStyle(
                      fontSize: format == 'A4' ? 10 : 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  if (displayCin.isNotEmpty)
                    pw.Text(
                      'CIN: $displayCin',
                      style: pw.TextStyle(
                        fontSize: format == 'A4' ? 10 : 8,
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
                    fontSize: format == 'A4' ? 16 : 12,
                    fontWeight: pw.FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Invoice No: $invoiceNumber',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 10 : 8,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Date: ${DateFormat('dd-MM-yyyy HH:mm').format(billingDate ?? DateTime.now())}',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 10 : 8,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: format == 'A4' ? 8 : 4),
        pw.Divider(color: primaryGreen, thickness: 1.5),
        pw.SizedBox(height: format == 'A4' ? 4 : 2),

        // Customer Info
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Billed To:',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 10 : 8,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.Text(
                  customerName,
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 12 : 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (customerPhone != null && customerPhone.isNotEmpty)
                  pw.Text(
                    'Phone: $customerPhone',
                    style: pw.TextStyle(
                      fontSize: format == 'A4' ? 10 : 8,
                    ),
                  ),
                if (customerLocation != null && customerLocation.isNotEmpty)
                  pw.Text(
                    'Location: $customerLocation',
                    style: pw.TextStyle(
                      fontSize: format == 'A4' ? 10 : 8,
                    ),
                  ),
                if (customerGstNo != null && customerGstNo.isNotEmpty)
                  pw.Text(
                    'GSTIN: $customerGstNo',
                    style: pw.TextStyle(
                      fontSize: format == 'A4' ? 10 : 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: format == 'A4' ? 16 : 8),
      ],
    );
