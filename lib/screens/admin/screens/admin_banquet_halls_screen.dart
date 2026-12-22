import 'package:material_ui/material_ui.dart';
import '../../banquet/models/banquet_models.dart';
import '../../banquet/services/banquet_service.dart';
import '../../banquet/widgets/banquet_hall_card.dart';
import '../../banquet/widgets/banquet_hall_detail_panel.dart';
import '../../banquet/widgets/banquet_hall_dialog.dart';
import '../../banquet/widgets/banquet_package_dialog.dart';
import '../services/hotel_building_service.dart';

class AdminBanquetHallsScreen extends StatefulWidget {
  const AdminBanquetHallsScreen({super.key});

  @override
  State<AdminBanquetHallsScreen> createState() => _AdminBanquetHallsScreenState();
}

class _AdminBanquetHallsScreenState extends State<AdminBanquetHallsScreen> {
  int _tab = 0;
  String _propertyId = '';
  String? _selectedBuildingId;
  String _search = '';
  List<Map<String, dynamic>> _buildings = const [];
  List<BanquetHall> _halls = const [];
  List<BanquetPackage> _packages = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (_propertyId.isEmpty) {
        final propId = await HotelBuildingService.resolveDefaultPropertyId();
        final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
        _propertyId = full?.propertyId ?? propId;
        final rawBlds = full?.data['buildings'];
        if (rawBlds is List) {
          _buildings = rawBlds.whereType<Map>().map((b) => Map<String, dynamic>.from(b)).toList();
        }
      }
      if (_propertyId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final results = await Future.wait([
        BanquetService.fetchHalls(propertyId: _propertyId, buildingId: _selectedBuildingId),
        BanquetService.fetchPackages(propertyId: _propertyId),
      ]);
      if (!mounted) return;
      setState(() {
        _halls = results[0] as List<BanquetHall>;
        _packages = results[1] as List<BanquetPackage>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = BanquetService.extractErrorMessage(e); });
    }
  }

  Future<void> _deletePackage(BanquetPackage p) async {
    try {
      await BanquetService.deletePackage(p.id);
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(BanquetService.extractErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    final q = _search.trim().toLowerCase();
    final filteredHalls = _halls.where((h) => q.isEmpty || h.name.toLowerCase().contains(q) || h.hallType.toLowerCase().contains(q) || h.buildingName.toLowerCase().contains(q)).toList();
    final filteredPackages = _packages.where((p) => q.isEmpty || p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q)).toList();

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.villa_rounded, size: 22, color: Color(0xFF7C3AED)),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Banquet Halls & Packages Setup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        Text('Admin configuration for halls, photos, pricing & packages/rentals', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_tab == 0 && _buildings.isNotEmpty)
                      DropdownButton<String?>(
                        value: _buildings.any((b) => b['id']?.toString() == _selectedBuildingId) ? _selectedBuildingId : null,
                        hint: const Text('All Buildings'),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('All Buildings')),
                          ..._buildings.map((b) => DropdownMenuItem<String?>(value: b['id']?.toString(), child: Text((b['name'] ?? 'Building').toString()))),
                        ],
                        onChanged: (v) { setState(() => _selectedBuildingId = v); _load(); },
                      ),
                    OutlinedButton.icon(onPressed: _load, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
                    ElevatedButton.icon(
                      onPressed: _propertyId.isEmpty
                          ? null
                          : () => showDialog<void>(
                                context: context,
                                builder: (_) => _tab == 0
                                    ? BanquetHallDialog(propertyId: _propertyId, buildings: _buildings, onSaved: _load)
                                    : BanquetPackageDialog(propertyId: _propertyId, onSaved: _load),
                              ),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: Text(_tab == 0 ? 'Add Banquet Hall' : 'Add Package / Rental'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text('Halls & Conference Rooms (${_halls.length})', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: _tab == 0 ? Colors.white : null)),
                  selected: _tab == 0,
                  selectedColor: const Color(0xFF0F172A),
                  onSelected: (_) => setState(() => _tab = 0),
                ),
                ChoiceChip(
                  label: Text('Packages & Rentals (${_packages.length})', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: _tab == 1 ? Colors.white : null)),
                  selected: _tab == 1,
                  selectedColor: const Color(0xFF0F172A),
                  onSelected: (_) => setState(() => _tab = 1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: _tab == 0 ? 'Search hall name, type, or building...' : 'Search package name or category...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                filled: true,
                fillColor: cardBg,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626)))
            else if (_tab == 0)
              _buildHallsGrid(filteredHalls, cardBg, borderColor, subBg)
            else
              _buildPackagesGrid(filteredPackages, cardBg, borderColor, subBg),
          ],
        ),
      ),
    );
  }

  Widget _buildHallsGrid(List<BanquetHall> items, Color cardBg, Color borderColor, Color subBg) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Center(child: Text('No banquet halls configured yet. Click "Add Banquet Hall" to create one.')),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = w >= 1120 ? 3 : (w >= 700 ? 2 : 1);
        final cardW = (w - 14 * (cols - 1)) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: items.map((h) => SizedBox(
                width: cardW,
                child: BanquetHallCard(
                  hall: h,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  subBg: subBg,
                  onTap: () => showBanquetHallDetailPanel(
                    context: context,
                    hall: h,
                    propertyId: _propertyId,
                    buildings: _buildings,
                    canEdit: true,
                    onMutated: _load,
                  ),
                ),
              )).toList(),
        );
      },
    );
  }

  Widget _buildPackagesGrid(List<BanquetPackage> items, Color cardBg, Color borderColor, Color subBg) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Center(child: Text('No packages or rentals configured yet.')),
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((p) => Container(
            width: 310,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () => showDialog<void>(context: context, builder: (_) => BanquetPackageDialog(propertyId: _propertyId, existing: p, onSaved: _load)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                      onPressed: () => _deletePackage(p),
                    ),
                  ],
                ),
                Text('${p.category}${p.eventType != null && p.eventType!.isNotEmpty ? ' • ${p.eventType}' : ''}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 4),
                Text('₹${p.price.toStringAsFixed(0)} / ${p.unit}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF16A34A))),
                if (p.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                ],
              ],
            ),
          )).toList(),
    );
  }
}
