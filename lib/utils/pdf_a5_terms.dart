part of 'pdf_a5_generator.dart';

pw.Widget _buildTermsAndSignature({
  required String term1,
  required String term2,
  required String term3,
  required String shopName,
  required PdfColor primaryGreen,
}) {
  return pw.Container(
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
                  pw.Text('Terms & Conditions',
                      style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryGreen)),
                  if (term1.isNotEmpty)
                    pw.Text(term1, style: const pw.TextStyle(fontSize: 7)),
                  if (term2.isNotEmpty)
                    pw.Text(term2, style: const pw.TextStyle(fontSize: 7)),
                  if (term3.isNotEmpty)
                    pw.Text(term3, style: const pw.TextStyle(fontSize: 7)),
                ],
              ),
            ),
            pw.Container(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'For $shopName',
                    style: pw.TextStyle(
                      fontSize: 7,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  pw.SizedBox(height: 18), // Space for signature
                  pw.Text(
                    'Authorized Signatory',
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
