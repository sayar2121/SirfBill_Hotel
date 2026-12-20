part of 'physical_count_audit_dialog.dart';

mixin _PhysicalCountAuditRowsMixin on State<PhysicalCountAuditDialog> {
  Widget _buildAuditItemRow(AuditRowItem row, bool isDark, bool isCompact) {
    final variance = row.varianceRecipeUom;
    final ing = row.ingredient;

    Color varianceColor = Colors.grey;
    String varianceText = '—';
    if (variance != null) {
      if (variance > 0) {
        varianceColor = Colors.teal;
        varianceText =
            '+${(variance / ((ing.recipeUom == 'G' || ing.recipeUom == 'ML') ? 1000 : 1)).toStringAsFixed(2)} ${ing.purchaseUom}';
      } else if (variance < 0) {
        varianceColor = Colors.red;
        varianceText =
            '${(variance / ((ing.recipeUom == 'G' || ing.recipeUom == 'ML') ? 1000 : 1)).toStringAsFixed(2)} ${ing.purchaseUom}';
      } else {
        varianceColor = Colors.green;
        varianceText = '0.00 (Balanced)';
      }
    }

    final countInput = SizedBox(
      height: 38,
      child: TextField(
        controller: row.countController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Enter count',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        ),
        style: const TextStyle(fontSize: 13),
      ),
    );

    final unitToggle = DropdownButton<String>(
      value: row.inputUom,
      isDense: true,
      isExpanded: true,
      underline: const SizedBox(),
      items: [
        DropdownMenuItem(
            value: 'PURCHASE',
            child: Text(ing.purchaseUom, style: const TextStyle(fontSize: 12))),
        DropdownMenuItem(
            value: 'RECIPE',
            child: Text(ing.recipeUom, style: const TextStyle(fontSize: 12))),
      ],
      onChanged: (val) {
        if (val != null) setState(() => row.inputUom = val);
      },
    );

    if (isCompact) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ing.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('${ing.code} • ${ing.storageLocation}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Book: ${ing.formattedStock}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 11.5)),
                    Text('Var: $varianceText',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11.5,
                            color: varianceColor)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(flex: 3, child: countInput),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: unitToggle),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Name & Storage
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ing.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                Text('${ing.code} • ${ing.storageLocation}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),

          // Book Balance
          Expanded(
            flex: 2,
            child: Text(ing.formattedStock,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          ),

          // Physical Count TextField
          Expanded(flex: 2, child: countInput),
          const SizedBox(width: 8),

          // Entry Unit Toggle
          Expanded(flex: 2, child: unitToggle),

          // Variance Result
          Expanded(
            flex: 2,
            child: Text(
              varianceText,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: varianceColor),
            ),
          ),
        ],
      ),
    );
  }
}
