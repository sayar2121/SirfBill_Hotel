part of 'pdf_a4_generator.dart';

pw.Widget _buildInvoiceFooter({
  required String format,
  required PdfColor primaryGreen,
  required String bankName,
  required String branchName,
  required String acHolder,
  required String acNumber,
  required String ifsc,
  required String upiId,
  required String shopName,
  required double roundedTotal,
  required String invoiceNumber,
  required pw.ImageProvider? qrImage,
  required double tax,
  required double subtotal,
  required double discount,
  required String? paymentMethod,
  required double grandTotal,
  required double roundOff,
  required String term1,
  required String term2,
  required String term3,
}) =>
    pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        // Bank Details, GST, Summary (Appended immediately after the table on the last page)
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: primaryGreen, width: 1),
          ),
          child: pw.Table(
            border: pw.TableBorder.symmetric(
              inside: pw.BorderSide(color: primaryGreen, width: 1),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(4),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(3),
            },
            children: [
              pw.TableRow(
                children: [
                  // Left Side: Bank Details & QR
                  pw.Container(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'Bank Details',
                                style: pw.TextStyle(
                                  fontSize: format == 'A4' ? 10 : 8,
                                  fontWeight: pw.FontWeight.bold,
                                  color: primaryGreen,
                                ),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text('Bank: $bankName',
                                  style: pw.TextStyle(
                                      fontSize: format == 'A4' ? 8 : 7)),
                              pw.Text('Branch: $branchName',
                                  style: pw.TextStyle(
                                      fontSize: format == 'A4' ? 8 : 7)),
                              pw.Text('A/C Name: $acHolder',
                                  style: pw.TextStyle(
                                      fontSize: format == 'A4' ? 8 : 7)),
                              pw.Text('A/C No: $acNumber',
                                  style: pw.TextStyle(
                                      fontSize: format == 'A4' ? 8 : 7)),
                              pw.Text('IFSC: $ifsc',
                                  style: pw.TextStyle(
                                      fontSize: format == 'A4' ? 8 : 7)),
                              if (upiId.isNotEmpty)
                                pw.Text('UPI: $upiId',
                                    style: pw.TextStyle(
                                        fontSize: format == 'A4' ? 8 : 7,
                                        fontWeight: pw.FontWeight.bold)),
                            ],
                          ),
                        ),
                        if (upiId.isNotEmpty)
                          pw.Column(
                            children: [
                              pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data:
                                    'upi://pay?pa=$upiId&pn=${Uri.encodeComponent(shopName)}&am=${roundedTotal.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent("Bill $invoiceNumber")}',
                                width: format == 'A4' ? 65 : 45,
                                height: format == 'A4' ? 65 : 45,
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                '₹${roundedTotal.toStringAsFixed(2)}',
                                style: pw.TextStyle(
                                  fontSize: format == 'A4' ? 7 : 6,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
                          )
                        else if (qrImage != null)
                          pw.Container(
                            width: format == 'A4' ? 70 : 50,
                            height: format == 'A4' ? 70 : 50,
                            child: pw.Image(qrImage),
                          ),
                      ],
                    ),
                  ),
                  // Middle: GST Summary
                  pw.Container(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'GST Summary',
                          style: pw.TextStyle(
                            fontSize: format == 'A4' ? 10 : 8,
                            fontWeight: pw.FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('CGST',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text((tax / 2).toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                          ],
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('SGST',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text((tax / 2).toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                          ],
                        ),
                        pw.Divider(color: PdfColors.grey300),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('GST Total',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7,
                                    fontWeight: pw.FontWeight.bold)),
                            pw.Text(tax.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7,
                                    fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Right: Amount Summary
                  pw.Container(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Taxable',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text(subtotal.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                          ],
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Discount',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text(discount.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                          ],
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Tax (GST)',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text(tax.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                          ],
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Payment Mode',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text(paymentMethod ?? 'CASH',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7,
                                    fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Grand Total',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text(grandTotal.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                          ],
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Round Off',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                            pw.Text(roundOff.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 8 : 7)),
                          ],
                        ),
                        pw.Divider(color: primaryGreen),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Rounded Total',
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 10 : 8,
                                    fontWeight: pw.FontWeight.bold,
                                    color: primaryGreen)),
                            pw.Text(roundedTotal.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: format == 'A4' ? 10 : 8,
                                    fontWeight: pw.FontWeight.bold,
                                    color: primaryGreen)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: primaryGreen, width: 1),
          ),
          child: pw.Table(
            border: pw.TableBorder.symmetric(
              inside: pw.BorderSide(color: primaryGreen, width: 1),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(7),
              1: const pw.FlexColumnWidth(3),
            },
            children: [
              pw.TableRow(
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Terms & Conditions',
                          style: pw.TextStyle(
                            fontSize: format == 'A4' ? 10 : 8,
                            fontWeight: pw.FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                        if (term1.isNotEmpty)
                          pw.Text(
                            term1,
                            style: pw.TextStyle(
                              fontSize: format == 'A4' ? 8 : 7,
                            ),
                          ),
                        if (term2.isNotEmpty)
                          pw.Text(
                            term2,
                            style: pw.TextStyle(
                              fontSize: format == 'A4' ? 8 : 7,
                            ),
                          ),
                        if (term3.isNotEmpty)
                          pw.Text(
                            term3,
                            style: pw.TextStyle(
                              fontSize: format == 'A4' ? 8 : 7,
                            ),
                          ),
                      ],
                    ),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.end,
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.SizedBox(height: format == 'A4' ? 15 : 10),
                        pw.Text(
                          'For $shopName',
                          style: pw.TextStyle(
                            fontSize: format == 'A4' ? 8 : 7,
                          ),
                        ),
                        pw.Text(
                          'Authorized Signatory',
                          style: pw.TextStyle(
                            fontSize: format == 'A4' ? 8 : 7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
