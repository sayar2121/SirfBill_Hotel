import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../notifiers/guest_crm_notifier.dart';
import '../../../providers/guest_crm_provider.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/module_screen_header.dart';
import '../models/guest_crm_models.dart';
import '../services/guest_crm_service.dart';
import '../widgets/guest_crm_form_dialog.dart';
import '../widgets/guest_profile_panel.dart';

class HotelGuestCrmScreen extends ConsumerStatefulWidget {
  const HotelGuestCrmScreen({super.key});

  @override
  ConsumerState<HotelGuestCrmScreen> createState() => _HotelGuestCrmScreenState();
}

class _HotelGuestCrmScreenState extends ConsumerState<HotelGuestCrmScreen> {
  String _profileTab = 'Overview';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(guestCrmProvider.notifier).ensureLoaded();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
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
      await ref.read(guestCrmProvider.notifier).deleteGuest(g.id);
      if (!mounted) return;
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
    final ctx = ref.watch(hotelPropertyContextProvider);
    final gState = ref.watch(guestCrmProvider);
    final notifier = ref.read(guestCrmProvider.notifier);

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
            ModuleScreenHeader(
              icon: Icons.people_alt_rounded,
              title: 'Guest CRM',
              subtitle: 'Guest profiles, loyalty tiers, stay history & identity documents',
              actions: [
                OutlinedButton.icon(
                  onPressed: gState.loading ? null : notifier.loadAll,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Refresh'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildKpis(gState.stats, cardBg, isDark),
            const SizedBox(height: 16),
            if (gState.error != null)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(gState.error!, style: const TextStyle(color: Color(0xFFDC2626)))),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 315, child: _buildGuestList(ctx.propertyId, gState, notifier, cardBg, borderColor, isDark)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildDetailArea(ctx.propertyId, gState, notifier, cardBg, borderColor, isDark)),
                ],
              )
            else ...[
              _buildGuestList(ctx.propertyId, gState, notifier, cardBg, borderColor, isDark),
              const SizedBox(height: 16),
              _buildDetailArea(ctx.propertyId, gState, notifier, cardBg, borderColor, isDark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailArea(String propertyId, GuestCrmState gState, GuestCrmNotifier notifier, Color cardBg, Color borderColor, bool isDark) {
    if (gState.loading && gState.selectedDetail == null) {
      return const AppDetailPanelSkeleton();
    }
    if (gState.selectedDetail == null) {
      return Container(
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Center(child: Text('Select a guest or click "Add Guest" to create one.')),
      );
    }
    return GuestProfilePanel(
      guest: gState.selectedDetail!,
      loadingDetail: gState.loadingDetail,
      activeTab: _profileTab,
      onTabChanged: (t) => setState(() => _profileTab = t),
      onEditProfile: () => showDialog<void>(
        context: context,
        builder: (_) => GuestCrmFormDialog(propertyId: propertyId, existing: gState.selectedDetail, onSaved: notifier.setSelected),
      ),
      onDeleteGuest: () => _deleteGuest(gState.selectedDetail!),
      onGuestUpdated: notifier.setSelected,
      cardBg: cardBg,
      borderColor: borderColor,
      isDark: isDark,
    );
  }

  Widget _buildKpis(GuestCrmStats stats, Color cardBg, bool isDark) {
    final kpis = [
      ('Total Guests', '${stats.totalGuests}', Icons.person_rounded, const Color(0xFF2563EB)),
      ('VIP Guests', '${stats.vipCount}', Icons.workspace_premium_rounded, const Color(0xFF16A34A)),
      ('Loyal Guests', '${stats.loyalCount}', Icons.star_rounded, const Color(0xFF7C3AED)),
      ('Repeat Guests', '${stats.repeatGuestsPercentage.toStringAsFixed(1)}%', Icons.repeat_rounded, const Color(0xFF0284C7)),
      ('New This Month', '${stats.newThisMonth}', Icons.calendar_month_rounded, const Color(0xFFEA580C)),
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

  Widget _buildGuestList(String propertyId, GuestCrmState gState, GuestCrmNotifier notifier, Color cardBg, Color borderColor, bool isDark) {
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
                onPressed: propertyId.isEmpty
                    ? null
                    : () => showDialog<void>(context: context, builder: (_) => GuestCrmFormDialog(propertyId: propertyId, onSaved: notifier.setSelected)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                icon: const Icon(Icons.add_rounded, size: 15),
                label: const Text('Add Guest', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), () => notifier.setSearch(v));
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
              final sel = gState.categoryFilter == c;
              return ChoiceChip(
                label: Text(c, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: sel ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)))),
                selected: sel,
                selectedColor: const Color(0xFF0F172A),
                onSelected: (_) => notifier.setCategory(c),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          if (gState.loading && gState.guests.isEmpty)
            const AppTableSkeleton(rows: 6, columns: 3)
          else if (gState.guests.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: Text('No guests found.')))
          else
            ...gState.guests.map((g) {
              final sel = gState.selectedDetail?.id == g.id;
              final color = _catColor(g.category);
              final initials = g.fullName.trim().split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => notifier.selectGuest(g),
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
