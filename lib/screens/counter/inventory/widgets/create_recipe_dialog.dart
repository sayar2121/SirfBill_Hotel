import 'package:material_ui/material_ui.dart';
import '../../../../models/restaurant_pos_models.dart';
import '../../../../services/restaurant/restaurant_menu_service.dart';
import '../models/inventory_models.dart';
import '../models/recipe_models.dart';
import '../services/inventory_api_service.dart';
import '../services/recipe_api_service.dart';

part 'create_recipe_dialog_models.dart';
part 'create_recipe_dialog_fields.dart';

class CreateRecipeDialog extends StatefulWidget {
  final RecipeModel? existingRecipe;
  final VoidCallback? onSaved;

  const CreateRecipeDialog({super.key, this.existingRecipe, this.onSaved});

  static Future<void> show(BuildContext context,
      {RecipeModel? existingRecipe, VoidCallback? onSaved}) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          CreateRecipeDialog(existingRecipe: existingRecipe, onSaved: onSaved),
    );
  }

  @override
  State<CreateRecipeDialog> createState() => _CreateRecipeDialogState();
}

class _CreateRecipeDialogState extends State<CreateRecipeDialog>
    with _RecipeDialogFieldBuildersMixin {
  final _formKey = GlobalKey<FormState>();
  @override
  final TextEditingController _yieldController =
      TextEditingController(text: '1.0');
  final TextEditingController _instructionsController = TextEditingController();
  final TextEditingController _variantController =
      TextEditingController(text: 'Standard');

  List<PosMenuItem> _menuItems = [];
  @override
  List<Ingredient> _ingredients = [];
  @override
  PosMenuItem? _selectedMenuItem;
  @override
  final List<_RecipeLineDraft> _lines = [];

  bool _isLoading = true;
  @override
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadDependencies();
  }

  @override
  void dispose() {
    _yieldController.dispose();
    _instructionsController.dispose();
    _variantController.dispose();
    for (final l in _lines) {
      l.qtyController.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDependencies() async {
    try {
      final items = await RestaurantMenuService.fetchMenuItems();
      final ings = await InventoryApiService.getIngredients();

      if (mounted) {
        setState(() {
          _menuItems = items;
          _ingredients = ings;
          _isLoading = false;

          if (widget.existingRecipe != null) {
            final er = widget.existingRecipe!;
            _variantController.text = er.variantName;
            _yieldController.text = er.yieldServings.toStringAsFixed(1);
            _instructionsController.text = er.instructions ?? '';
            _selectedMenuItem =
                items.where((m) => m.id == er.itemId).firstOrNull;

            for (final line in er.lines) {
              final matchedIng =
                  ings.where((i) => i.id == line.ingredientId).firstOrNull;
              _lines.add(_RecipeLineDraft(
                ingredient: matchedIng,
                initialQty: line.quantityRequired,
                initialUnit: line.unit,
              ));
            }
          }

          if (_lines.isEmpty) {
            _lines.add(_RecipeLineDraft(
              ingredient: ings.isNotEmpty ? ings.first : null,
              initialUnit: ings.isNotEmpty
                  ? (ings.first.recipeUom.isNotEmpty
                      ? ings.first.recipeUom
                      : 'G')
                  : 'G',
            ));
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  double get _estimatedTotalBatchCost {
    double total = 0.0;
    for (final line in _lines) {
      final ing = line.ingredient;
      if (ing != null) {
        final qty = double.tryParse(line.qtyController.text) ?? 0.0;
        final fromUnit = line.unit.trim().toUpperCase();
        final targetUom = (ing.recipeUom.isNotEmpty ? ing.recipeUom : 'G')
            .trim()
            .toUpperCase();
        double normQty = qty;
        if (fromUnit == 'KG' &&
            (targetUom == 'G' || targetUom == 'GRAM' || targetUom == 'GRAMS')) {
          normQty = qty * 1000.0;
        } else if ((fromUnit == 'G' || fromUnit == 'GRAM') &&
            targetUom == 'KG') {
          normQty = qty / 1000.0;
        } else if (fromUnit == 'LTR' &&
            (targetUom == 'ML' || targetUom == 'MILLILITER')) {
          normQty = qty * 1000.0;
        } else if (fromUnit == 'ML' && targetUom == 'LTR') {
          normQty = qty / 1000.0;
        }
        final convFactor =
            ing.uomConversionFactor > 0 ? ing.uomConversionFactor : 1.0;
        final unitCost = (ing.costPerPurchaseUnit > 0
            ? (ing.costPerPurchaseUnit / convFactor)
            : 0.0);
        total += (normQty * unitCost);
      }
    }
    return total;
  }

  @override
  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMenuItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a menu dish from the POS catalog.')));
      return;
    }
    if (_lines.isEmpty || _lines.any((l) => l.ingredient == null)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please add valid ingredients to all recipe lines.')));
      return;
    }

    setState(() => _isSaving = true);
    try {
      final yieldVal = double.tryParse(_yieldController.text) ?? 1.0;
      final outletId = await RecipeApiService.getResolvedOutletId();
      final payload = {
        if (widget.existingRecipe != null) 'id': widget.existingRecipe!.id,
        if (outletId.isNotEmpty) 'outlet_id': outletId,
        'item_id': _selectedMenuItem!.id,
        'variant_name': _variantController.text.trim().isEmpty
            ? 'Standard'
            : _variantController.text.trim(),
        'yield_servings': yieldVal,
        'instructions': _instructionsController.text.trim().isEmpty
            ? null
            : _instructionsController.text.trim(),
        'lines': _lines.map((l) {
          final qty = double.tryParse(l.qtyController.text) ?? 1.0;
          return {
            'ingredient_id': l.ingredient!.id,
            'quantity_required': qty,
            'unit': l.unit,
          };
        }).toList(),
      };

      await RecipeApiService.createOrUpdateRecipe(payload);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Recipe Bill of Materials (BOM) saved successfully!'),
          backgroundColor: Color(0xFF10B981),
        ));
        Navigator.pop(context);
        widget.onSaved?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to save recipe: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = MediaQuery.of(context).size.width < 600;

    return Dialog(
      insetPadding:
          EdgeInsets.symmetric(horizontal: isCompact ? 12 : 32, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      child: Container(
        width: 820,
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.90),
        padding: EdgeInsets.all(isCompact ? 14 : 24),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, isDark),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDishAndYieldSelectors(isDark),
                            const SizedBox(height: 14),
                            _buildLinesHeader(),
                            const SizedBox(height: 8),
                            _buildLinesList(isDark),
                            const SizedBox(height: 12),
                            _buildEstimatedCostSummary(isDark),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildActions(context),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final isEdit = widget.existingRecipe != null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.menu_book_rounded,
              color: Color(0xFF10B981), size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEdit ? 'Edit Recipe BOM' : 'Create Recipe BOM',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A)),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                'Map menu dishes to raw commodities with automatic Dual-UOM normalization',
                style: TextStyle(
                    fontSize: 11.5,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, size: 20)),
      ],
    );
  }

  Widget _buildDishAndYieldSelectors(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxWidth < 480;
          final dishDropdown = DropdownButtonFormField<PosMenuItem>(
            initialValue: _selectedMenuItem,
            isExpanded: true,
            decoration: const InputDecoration(
                labelText: 'Menu Item / Dish *',
                border: OutlineInputBorder(),
                isDense: true),
            items: _menuItems
                .map((m) => DropdownMenuItem(
                      value: m,
                      child: Text('${m.name} (₹${m.price.toStringAsFixed(0)})',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (val) => setState(() => _selectedMenuItem = val),
            validator: (v) => v == null ? 'Select dish' : null,
          );
          final variantField = TextFormField(
            controller: _variantController,
            decoration: const InputDecoration(
                labelText: 'Variant',
                hintText: 'Standard / Half / Full',
                border: OutlineInputBorder(),
                isDense: true),
          );
          final yieldField = TextFormField(
            controller: _yieldController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Yield (Servings) *',
                border: OutlineInputBorder(),
                isDense: true),
            validator: (v) =>
                (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter > 0' : null,
            onChanged: (_) => setState(() {}),
          );

          return Column(
            children: [
              if (isSmall) ...[
                dishDropdown,
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: variantField),
                    const SizedBox(width: 10),
                    Expanded(child: yieldField),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(flex: 4, child: dishDropdown),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: variantField),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: yieldField),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              TextFormField(
                controller: _instructionsController,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText:
                        'Culinary Preparation & Plating Notes (Optional)',
                    border: OutlineInputBorder(),
                    isDense: true),
              ),
            ],
          );
        },
      ),
    );
  }
}
