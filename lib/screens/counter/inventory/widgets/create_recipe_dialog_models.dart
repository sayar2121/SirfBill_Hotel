part of 'create_recipe_dialog.dart';

class _RecipeLineDraft {
  Ingredient? ingredient;
  final TextEditingController qtyController =
      TextEditingController(text: '100');
  String unit = 'G';
  _RecipeLineDraft(
      {this.ingredient, double initialQty = 100.0, String? initialUnit}) {
    qtyController.text = initialQty
        .toStringAsFixed(initialQty.truncateToDouble() == initialQty ? 0 : 2);
    if (initialUnit != null) unit = initialUnit;
  }
}
