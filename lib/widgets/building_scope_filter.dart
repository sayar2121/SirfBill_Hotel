import 'package:material_ui/material_ui.dart';
import '../notifiers/hotel_property_context_notifier.dart';

/// Shared building filter dropdown: active (All Buildings + each building) for Admin/Owner, disabled & locked for building officers.
class BuildingScopeFilter extends StatelessWidget {
  final HotelPropertyContextState propCtx;
  final String? selectedBuildingId;
  final ValueChanged<String?> onChanged;
  final Color? fillColor;
  final double width;

  const BuildingScopeFilter({
    super.key,
    required this.propCtx,
    required this.selectedBuildingId,
    required this.onChanged,
    this.fillColor,
    this.width = 195,
  });

  @override
  Widget build(BuildContext context) {
    if (propCtx.buildings.isEmpty) return const SizedBox.shrink();

    final restricted = propCtx.isBuildingRestricted;
    final effectiveVal = restricted
        ? propCtx.lockedBuildingId
        : (propCtx.buildings.any((b) => b['id']?.toString() == selectedBuildingId) ? selectedBuildingId : null);

    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String?>(
        isExpanded: true,
        initialValue: effectiveVal,
        decoration: InputDecoration(
          labelText: restricted ? 'Assigned Building' : 'Building',
          isDense: true,
          enabled: !restricted,
          filled: fillColor != null || restricted,
          fillColor: restricted ? const Color(0xFFF1F5F9) : fillColor,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        items: [
          if (!restricted)
            const DropdownMenuItem<String?>(value: null, child: Text('All Buildings', overflow: TextOverflow.ellipsis)),
          ...propCtx.buildings.map((b) => DropdownMenuItem<String?>(
                value: b['id']?.toString(),
                child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis),
              )),
        ],
        onChanged: restricted ? null : onChanged,
      ),
    );
  }
}
