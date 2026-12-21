import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/guest_crm_models.dart';
import '../services/guest_crm_service.dart';
import '../widgets/guest_crm_form_dialog.dart';
import '../widgets/guest_profile_panel.dart';

class HotelGuestCrmScreen extends StatefulWidget {
  const HotelGuestCrmScreen({super.key});

  @override
  State<HotelGuestCrmScreen> createState() => _HotelGuestCrmScreenState();
}

class _HotelGuestCrmScreenState extends State<HotelGuestCrmScreen> {
  String _propertyId = '';
  String _search = '';
  String _filter = 'All';
  String _profileTab = 'Overview';
  Timer? _debounce;

  bool _loading = true;
  bool _loadingDetail = false;
  String? _error;

  GuestCrmStats _stats = const GuestCrmStats();
  List<GuestCrmProfile> _guests = const [];
  GuestCrmProfile? _selectedDetail;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _initAndLoad() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_propertyId.isEmpty) {
        final propId = await HotelBuildingService.resolveDefaultPropertyId();
        final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
        _propertyId = full?.propertyId ?? propId;
      }
      if (_propertyId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final results = await Future.wait([
        GuestCrmService.fetchStats(_propertyId),
        GuestCrmService.fetchGuests(
          propertyId: _propertyId,
          q: _search,
          category: _filter,
        ),
      ]);
      if (!mounted) return;
      final list = results[1] as List<GuestCrmProfile>;
      setState(() {
        _stats = results[0] as GuestCrmStats;
        _guests = list;
        _loading = false;
      });
      if (list.isNotEmpty) {
        final keepId = _selectedDetail?.id;
        final target = list.where((g) => g.id == keepId).firstOrNull ?? list.first;
        _loadDetail(target);
      } else {
        setState(() => _selectedDetail = null);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = GuestCrmService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadDetail(GuestCrmProfile summary) async {
    setState(() {
      _selectedDetail = summary;
      _loadingDetail = true;
    });
    try {
      final full = await GuestCrmService.fetchGuestDetail(summary.id);
      if (!mounted) return;
      setState(() {
        _selectedDetail = full;
        _loadingDetail = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  Future<void> _deleteGuest(GuestCrmProfile g) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Guest'),
        content: Text('Delete ${g.fullName}? Guests with active or historical folio reservations cannot be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await GuestCrmService.deleteGuest(g.id);
      if (!mounted) return;
      _selectedDetail = null;
      _initAndLoad();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted ${g.fullName}.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(GuestCrmService.extractErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final isWide = MediaQuery.of(context).size.width >= 1020;

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKpis(cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))),
              ),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 315, child: _buildGuestList(cardBg, borderColor, isDark)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildDetailArea(cardBg, borderColor, isDark)),
                ],
              )
            else ...[
              _buildGuestList(cardBg, borderColor, isDark),
              const SizedBox(height: 16),
              _buildDetailArea(cardBg, borderColor, isDark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailArea(Color cardBg, Color borderColor, bool isDark) {
    if (_loading && _selectedDetail == null) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()));
    }
    if (_selectedDetail == null) {
      return Container(
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Center(child: Text('Select a guest or click "Add Guest" to create one.')),
      );
    }
    return GuestProfilePanel(
      guest: _selectedDetail!,
      loadingDetail: _loadingDetail,
      activeTab: _profileTab,
      onTabChanged: (t) => setState(() => _profileTab = t),
      onEditProfile: () => showDialog<void>(
        context: context,
        builder: (_) => GuestCrmFormDialog(
          propertyId: _propertyId,
          existing: _selectedDetail,
          onSaved: (updated) {
            setState(() => _selectedDetail = updated);
            _initAndLoad();
          },
        ),
      ),
      onDeleteGuest: () => _deleteGuest(_selectedDetail!),
      onGuestUpdated: (updated) {
        setState(() => _selectedDetail = updated);
        _initAndLoad();
      },
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
    );
  }

  Widget _buildKpis(Color cardBg, Color borderColor, bool isDark) {
    final kpis = [
      ('Total Guests', '${_stats.totalGuests}', Icons.person_rounded, const Color(0xFF2563EB)),
      ('VIP Guests', '${_stats.vipCount}', Icons.workspace_premium_rounded, const Color(0xFF16A34A)),
      ('Loyal Guests', '${_stats.loyalCount}', Icons.star_rounded, const Color(0xFF7C3AED)),
      ('Repeat Guests', '${_stats.repeatGuestsPercentage.toStringAsFixed(1)}%', Icons.repeat_rounded, const Color(0xFF0284C7)),
      ('New This Month', '${_stats.newThisMonth}', Icons.calendar_month_rounded, const Color(0xFFEA580C)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = ((constraints.maxWidth - 48) / 5).clamp(170.0, 280.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: w,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: k.$4.withValues(alpha: isDark ? 0.3 : 0.18)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 19, backgroundColor: k.$4.withValues(alpha: 0.12), child: Icon(k.$3, color: k.$4, size: 19)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          Text(k.$2, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildGuestList(Color cardBg, Color borderColor, bool isDark) {
    final fieldFill = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Guest List', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ElevatedButton.icon(
                onPressed: _propertyId.isEmpty
                    ? null
                    : () => showDialog<void>(
                          context: context,
                          builder: (_) => GuestCrmFormDialog(
                            propertyId: _propertyId,
                            onSaved: (created) {
                              setState(() => _selectedDetail = created);
                              _initAndLoad();
                            },
                          ),
                        ),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                icon: const Icon(Icons.add_rounded, size: 15),
                label: const Text('Add Guest', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) {
              _search = v;
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), _initAndLoad);
            },
            decoration: InputDecoration(
              hintText: 'Search name, phone, email, code...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              isDense: true,
              filled: true,
              fillColor: fieldFill,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: ['All', 'VIP', 'Corporate', 'Loyal', 'Regular'].map((c) {
              final sel = _filter == c;
              return ChoiceChip(
                label: Text(c, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: sel ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)))),
                selected: sel,
                selectedColor: const Color(0xFF0F172A),
                onSelected: (_) {
                  setState(() => _filter = c);
                  _initAndLoad();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          if (_loading && _guests.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: CircularProgressIndicator()))
          else if (_guests.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: Text('No guests found.')))
          else
            ..._guests.map((g) {
              final sel = _selectedDetail?.id == g.id;
              final color = _catColor(g.category);
              final initials = g.fullName.trim().split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => _loadDetail(g),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF1D4ED8).withValues(alpha: 0.07) : fieldFill,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: sel ? const Color(0xFF1D4ED8) : borderColor, width: sel ? 1.4 : 1),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(radius: 19, backgroundColor: color.withValues(alpha: 0.14), child: Text(initials.isEmpty ? 'G' : initials, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color))),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.fullName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              Text(g.phone, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Text(g.category, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Color _catColor(String cat) {
    return switch (cat) {
      'VIP' => const Color(0xFF1D4ED8),
      'Corporate' => const Color(0xFF2563EB),
      'Loyal' => const Color(0xFF7C3AED),
      _ => const Color(0xFF16A34A),
    };
  }
}
