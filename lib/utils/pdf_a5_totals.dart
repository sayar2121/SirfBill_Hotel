part of 'pdf_a5_generator.dart';

pw.Widget _buildTotals({
  required double subtotal,
  required double discount,
  required double tax,
  required double grandTotal,
  required double roundedTotal,
  required double roundOff,
  String? paymentMethod,
  pw.ImageProvider? qrImage,
  required String bankName,
  required String branchName,
  required String acHolder,
  required String acNumber,
  required String ifsc,
  String upiId = '',
  String shopName = '',
  String invoiceNumber = '',
  required PdfColor primaryGreen,
}) {
  return pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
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
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(4),
            3: const pw.FlexColumnWidth(4),
          },
          children: [
            pw.TableRow(
              children: [
                pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Bank Details',
                          style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: primaryGreen)),
                      pw.Text('Bank: $bankName',
                          style: const pw.TextStyle(fontSize: 7)),
                      pw.Text('Branch: $branchName',
                          style: const pw.TextStyle(fontSize: 7)),
                      pw.Text('A/C Name: $acHolder',
                          style: const pw.TextStyle(fontSize: 7)),
                      pw.Text('A/C No: $acNumber',
                          style: const pw.TextStyle(fontSize: 7)),
                      pw.Text('IFSC: $ifsc',
                          style: const pw.TextStyle(fontSize: 7)),
                      if (upiId.isNotEmpty)
                        pw.Text('UPI: $upiId',
                            style: pw.TextStyle(
                                fontSize: 7, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Center(
                    child: upiId.isNotEmpty
                        ? pw.Column(
                            mainAxisAlignment: pw.MainAxisAlignment.center,
                            children: [
                              pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data:
                                    'upi://pay?pa=$upiId&pn=${Uri.encodeComponent(shopName)}&am=${roundedTotal.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent("Bill $invoiceNumber")}',
                                width: 55,
                                height: 55,
                              ),
                              pw.SizedBox(height: 1),
                              pw.Text(
                                '₹${roundedTotal.toStringAsFixed(2)}',
                                style: pw.TextStyle(
                                  fontSize: 6,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
                          )
                        : (qrImage != null
                            ? pw.Image(qrImage, width: 60, height: 60)
                            : pw.SizedBox()),
                  ),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('GST Summary',
                          style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: primaryGreen)),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('CGST',
                              style: const pw.TextStyle(fontSize: 7)),
                          pw.Text((tax / 2).toStringAsFixed(2),
                              style: const pw.TextStyle(fontSize: 7)),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('SGST',
                              style: const pw.TextStyle(fontSize: 7)),
                          pw.Text((tax / 2).toStringAsFixed(2),
                              style: const pw.TextStyle(fontSize: 7)),
                        ],
                      ),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('GST Total',
                              style: pw.TextStyle(
                                  fontSize: 7, fontWeight: pw.FontWeight.bold)),
                          pw.Text(tax.toStringAsFixed(2),
                              style: pw.TextStyle(
                                  fontSize: 7, fontWeight: pw.FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Taxable',
                                style: const pw.TextStyle(fontSize: 7)),
                            pw.Text(subtotal.toStringAsFixed(2),
                                style: const pw.TextStyle(fontSize: 7))
                          ]),
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Discount',
                                style: const pw.TextStyle(fontSize: 7)),
                            pw.Text(discount.toStringAsFixed(2),
                                style: const pw.TextStyle(fontSize: 7))
                          ]),
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Tax (GST)',
                                style: const pw.TextStyle(fontSize: 7)),
                            pw.Text(tax.toStringAsFixed(2),
                                style: const pw.TextStyle(fontSize: 7))
                          ]),
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Payment Mode',
                                style: const pw.TextStyle(fontSize: 7)),
                            pw.Text(paymentMethod ?? 'CASH',
                                style: pw.TextStyle(
                                    fontSize: 7,
                                    fontWeight: pw.FontWeight.bold))
                          ]),
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Grand Total',
                                style: const pw.TextStyle(fontSize: 7)),
                            pw.Text(grandTotal.toStringAsFixed(2),
                                style: const pw.TextStyle(fontSize: 7))
                          ]),
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Round Off',
                                style: const pw.TextStyle(fontSize: 7)),
                            pw.Text(roundOff.toStringAsFixed(2),
                                style: const pw.TextStyle(fontSize: 7))
                          ]),
                      pw.Divider(color: primaryGreen),
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Rounded Total',
                                style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.bold,
                                    color: primaryGreen)),
                            pw.Text(roundedTotal.toStringAsFixed(2),
                                style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.bold,
                                    color: primaryGreen))
                          ]),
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
}
