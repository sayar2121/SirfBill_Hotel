import 'package:material_ui/material_ui.dart';
import '../notifiers/hotel_property_context_notifier.dart';

/// Shared building filter dropdown for Admin/Owner, or locked building badge for building-scoped officers.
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
    this.width = 190,
  });

  @override
  Widget build(BuildContext context) {
    if (propCtx.buildings.isEmpty) return const SizedBox.shrink();

    if (propCtx.isBuildingRestricted) {
      final bName = propCtx.buildings
              .where((b) => b['id']?.toString() == propCtx.lockedBuildingId)
              .firstOrNull?['name']
              ?.toString() ??
          'Assigned Building';
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF1D4ED8).withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.apartment_rounded, size: 16, color: Color(0xFF1D4ED8)),
            const SizedBox(width: 6),
            Text(bName, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
          ],
        ),
      );
    }

    final validVal = propCtx.buildings.any((b) => b['id']?.toString() == selectedBuildingId) ? selectedBuildingId : null;
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String?>(
        isExpanded: true,
        initialValue: validVal,
        decoration: InputDecoration(
          labelText: 'Building',
          isDense: true,
          filled: fillColor != null,
          fillColor: fillColor,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        items: [
          const DropdownMenuItem<String?>(value: null, child: Text('All Buildings', overflow: TextOverflow.ellipsis)),
          ...propCtx.buildings.map((b) => DropdownMenuItem<String?>(
                value: b['id']?.toString(),
                child: Text((b['name'] ?? 'Building').toString(), overflow: TextOverflow.ellipsis),
              )),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
