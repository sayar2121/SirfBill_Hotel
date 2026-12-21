part of 'create_recipe_dialog.dart';

mixin _RecipeDialogFieldBuildersMixin on State<CreateRecipeDialog> {
  List<_RecipeLineDraft> get _lines;
  List<Ingredient> get _ingredients;
  PosMenuItem? get _selectedMenuItem;
  bool get _isSaving;
  double get _estimatedTotalBatchCost;
  TextEditingController get _yieldController;
  Future<void> _saveRecipe();

  Widget _buildLinesHeader() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        const Text('RAW INGREDIENT REQUIREMENTS (DUAL-UOM)',
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _lines.add(_RecipeLineDraft(
                ingredient: _ingredients.isNotEmpty ? _ingredients.first : null,
                initialUnit: _ingredients.isNotEmpty
                    ? (_ingredients.first.recipeUom.isNotEmpty
                        ? _ingredients.first.recipeUom
                        : 'G')
                    : 'G',
              ));
            });
          },
          icon: const Icon(Icons.add, size: 14),
          label: const Text('Add Ingredient', style: TextStyle(fontSize: 11.5)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildLinesList(bool isDark) {
    final units = [
      'G',
      'KG',
      'ML',
      'LTR',
      'PCS',
      'DOZEN',
      'PORTION',
      'TSP',
      'TBSP'
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 500;
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _lines.length,
          itemBuilder: (context, index) {
            final line = _lines[index];
            final ingDropdown = DropdownButtonFormField<Ingredient>(
              initialValue: line.ingredient,
              isExpanded: true,
              decoration: const InputDecoration(
                  labelText: 'Ingredient',
                  isDense: true,
                  border: OutlineInputBorder()),
              items: _ingredients
                  .map((i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                          '${i.name} (₹${i.costPerPurchaseUnit.toStringAsFixed(1)}/${i.purchaseUom})',
                          overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  line.ingredient = val;
                  if (val != null && val.recipeUom.isNotEmpty) {
                    line.unit = val.recipeUom;
                  }
                });
              },
            );

            final qtyField = TextFormField(
              controller: line.qtyController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Quantity',
                  isDense: true,
                  border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            );

            final uomDropdown = DropdownButtonFormField<String>(
              initialValue: units.contains(line.unit) ? line.unit : 'G',
              isExpanded: true,
              decoration: const InputDecoration(
                  labelText: 'UOM Unit',
                  isDense: true,
                  border: OutlineInputBorder()),
              items: units
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (val) => setState(() => line.unit = val ?? 'G'),
            );

            final deleteBtn = IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Color(0xFFEF4444), size: 20),
              onPressed: _lines.length <= 1
                  ? null
                  : () => setState(() => _lines.removeAt(index)),
            );

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0)),
              ),
              child: isSmall
                  ? Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: ingDropdown),
                            const SizedBox(width: 4),
                            deleteBtn,
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: qtyField),
                            const SizedBox(width: 8),
                            Expanded(child: uomDropdown),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(flex: 4, child: ingDropdown),
                        const SizedBox(width: 10),
                        Expanded(flex: 2, child: qtyField),
                        const SizedBox(width: 10),
                        Expanded(flex: 2, child: uomDropdown),
                        const SizedBox(width: 8),
                        deleteBtn,
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildEstimatedCostSummary(bool isDark) {
    final batchCost = _estimatedTotalBatchCost;
    final yieldVal = double.tryParse(_yieldController.text) ?? 1.0;
    final portionCost = yieldVal > 0 ? (batchCost / yieldVal) : batchCost;
    final sellingPrice = _selectedMenuItem?.price ?? 0.0;
    final foodCostPct =
        sellingPrice > 0 ? ((portionCost / sellingPrice) * 100) : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(
              'Batch: ₹${batchCost.toStringAsFixed(2)} • Portion: ₹${portionCost.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF047857))),
          Text(
              'Food Cost: ${foodCostPct.toStringAsFixed(1)}% (Selling Price: ₹${sellingPrice.toStringAsFixed(0)})',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: foodCostPct > 35
                      ? const Color(0xFFEF4444)
                      : (foodCostPct > 30
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF047857)))),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: _isSaving ? null : _saveRecipe,
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('Save Recipe BOM',
                    style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
