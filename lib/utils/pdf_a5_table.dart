part of 'pdf_a5_generator.dart';

pw.Widget _buildTable({
  required List<dynamic> chunk,
  required int startIndex,
  required PdfColor primaryGreen,
}) {
  return pw.Table(
    border: pw.TableBorder.all(color: primaryGreen, width: 0.5),
    columnWidths: const {
      0: pw.FlexColumnWidth(1),
      1: pw.FlexColumnWidth(5),
      2: pw.FlexColumnWidth(2),
      3: pw.FlexColumnWidth(2),
      4: pw.FlexColumnWidth(1.5),
      5: pw.FlexColumnWidth(1.5),
      6: pw.FlexColumnWidth(1.5),
      7: pw.FlexColumnWidth(1.5),
      8: pw.FlexColumnWidth(1.5),
      9: pw.FlexColumnWidth(1.5),
      10: pw.FlexColumnWidth(2.5),
    },
    children: [
      pw.TableRow(
        decoration: pw.BoxDecoration(color: primaryGreen),
        children: [
          'S.No',
          'Item Name',
          'Batch',
          'Expiry',
          'HSN',
          'Qty',
          'MRP',
          'Disc%',
          'CGST%',
          'SGST%',
          'Total'
        ]
            .map((text) => pw.Padding(
                  padding:
                      const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: pw.Text(
                    text,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 7,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ))
            .toList(),
      ),
      ...chunk.asMap().entries.map((entry) {
        int idx = startIndex + entry.key;
        var item = entry.value;
        String itemName = item['name']?.toString().split(' - Item')[0] ?? '';

        return pw.TableRow(
          children: [
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text('${idx + 1}',
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.center),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text(itemName, style: const pw.TextStyle(fontSize: 7)),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text(item['batch']?.toString() ?? '-',
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.center),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text(item['expiry']?.toString() ?? '-',
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.center),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text(item['hsn']?.toString() ?? '-',
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.center),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text(FormatUtils.formatQty(item),
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.center),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text(
                  PdfA5Generator._parseDouble(item['mrp']).toStringAsFixed(2),
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.right),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text('${item['discount']?.toString() ?? '0'}%',
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.right),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text('${item['cgst']?.toString() ?? '0'}%',
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.right),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text('${item['sgst']?.toString() ?? '0'}%',
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.right),
            ),
            pw.Padding(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
              child: pw.Text(
                  PdfA5Generator._parseDouble(item['total']).toStringAsFixed(2),
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.right),
            ),
          ],
        );
      }),
    ],
  );
}
