part of 'pdf_a4_generator.dart';

pw.Widget _buildInvoiceItemsTable({
  required List<Map<String, dynamic>> items,
  required PdfColor primaryGreen,
  required String format,
}) =>
    pw.Table(
      border: pw.TableBorder(
        left: pw.BorderSide(color: primaryGreen, width: 0.5),
        right: pw.BorderSide(color: primaryGreen, width: 0.5),
        top: pw.BorderSide(color: primaryGreen, width: 0.5),
        bottom: pw.BorderSide(color: primaryGreen, width: 0.5),
        verticalInside: pw.BorderSide(
          color: primaryGreen,
          width: 0.5,
        ),
        horizontalInside: pw.BorderSide.none,
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(0.5),
        1: const pw.FlexColumnWidth(2.5),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(1),
        5: const pw.FlexColumnWidth(0.8),
        6: const pw.FlexColumnWidth(0.8),
        7: const pw.FlexColumnWidth(0.8),
        8: const pw.FlexColumnWidth(0.8),
        9: const pw.FlexColumnWidth(0.8),
        10: const pw.FlexColumnWidth(1),
      },
      children: [
        // Header row
        pw.TableRow(
          repeat: true,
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
            'Total',
          ]
              .map(
                (text) => pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    text,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: format == 'A4' ? 8 : 7,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
              )
              .toList(),
        ),
        // Data rows
        ...items.asMap().entries.map((entry) {
          int idx = entry.key;
          var item = entry.value;
          return pw.TableRow(
            children: [
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  '${idx + 1}',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  item['name'],
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  item['batch']?.toString() ?? '-',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  item['expiry']?.toString() ?? '-',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  item['hsn']?.toString() ?? '-',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  FormatUtils.formatQty(item),
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  (item['mrp'] ?? 0.0).toStringAsFixed(2),
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  '${item['discount']?.toString() ?? '0'}%',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  '${item['cgst']?.toString() ?? '0'}%',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  '${item['sgst']?.toString() ?? '0'}%',
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                  vertical: format == 'A4' ? 4 : 2,
                  horizontal: 4,
                ),
                child: pw.Text(
                  (item['total'] ?? 0.0).toStringAsFixed(2),
                  style: pw.TextStyle(
                    fontSize: format == 'A4' ? 8 : 7,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          );
        }),
      ],
    );
