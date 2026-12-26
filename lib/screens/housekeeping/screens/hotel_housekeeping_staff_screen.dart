import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../widgets/app_skeletons.dart';
import '../../admin/models/staff_hr_models.dart';
import '../../admin/services/staff_hr_service.dart';
import '../../admin/widgets/employee_card.dart';
import '../../admin/widgets/staff_detail_panel.dart';
import '../../admin/widgets/staff_registration_dialog.dart';

class HotelHousekeepingStaffScreen extends ConsumerStatefulWidget {
  const HotelHousekeepingStaffScreen({super.key});

  @override
  ConsumerState<HotelHousekeepingStaffScreen> createState() => _HotelHousekeepingStaffScreenState();
}

class _HotelHousekeepingStaffScreenState extends ConsumerState<HotelHousekeepingStaffScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _deptFilter = 'Housekeeping';
  String _desigFilter = 'All';
  String _statusFilter = 'All';
  String _genderFilter = 'All';
  bool _loading = true;
  String _propertyId = '';
  List<StaffMember> _staff = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(staffHrProvider.notifier).ensureLoaded();
        _fetchServerStaff();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchServerStaff() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      _propertyId = ctx.propertyId;
      if (_propertyId.isEmpty) {
        if (mounted) setState(() { _staff = const []; _loading = false; });
        return;
      }
      final list = await StaffHrService.fetchStaff(
        _propertyId,
        department: _deptFilter,
        designation: _desigFilter,
        workStatus: _statusFilter,
        gender: _genderFilter,
        q: _searchCtrl.text.trim(),
      );
      final localFiltered = _genderFilter == 'All'
          ? list
          : list.where((s) => s.gender.toLowerCase() == _genderFilter.toLowerCase()).toList();
      if (mounted) setState(() { _staff = localFiltered; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _fetchServerStaff);
  }

  void _openEditStaffDialog(StaffMember existing) {
    final propCtx = ref.read(hotelPropertyContextProvider);
    showDialog<bool>(
      context: context,
      builder: (_) => StaffRegistrationDialog(
        propertyId: propCtx.propertyId,
        buildings: propCtx.buildings,
        existing: existing,
        onSaved: () {
          ref.read(staffHrProvider.notifier).loadAll();
          _fetchServerStaff();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hrState = ref.watch(staffHrProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    final allDepts = ['All', ...hrState.propertyDepartments];
    final deptDesigs = hrState.designationsForDepartment(_deptFilter);
    final desigs = <String>{'All', ...deptDesigs}.toList();
    if (!desigs.contains(_desigFilter)) _desigFilter = 'All';

    final freeCount = _staff.where((s) => s.workStatus.toLowerCase() == 'free').length;
    final busyCount = _staff.where((s) => ['assigned', 'working'].contains(s.workStatus.toLowerCase())).length;
    final leaveCount = _staff.where((s) => s.workStatus.toLowerCase() == 'onleave').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.badge_rounded, size: 22, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Housekeeping Staff Directory', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      Text('Live staff status, assignments, shifts, attendance & performance', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
              OutlinedButton.icon(onPressed: _loading ? null : _fetchServerStaff, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 900 ? 4 : 2;
              final itemW = (c.maxWidth - 12 * (cols - 1)) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _kpi('Staff Found', '${_staff.length}', Icons.badge_rounded, const Color(0xFF1D4ED8), cardBg, borderColor, itemW),
                  _kpi('Free / Ready', '$freeCount', Icons.check_circle_outline_rounded, const Color(0xFF16A34A), cardBg, borderColor, itemW),
                  _kpi('Assigned / Working', '$busyCount', Icons.cleaning_services_rounded, const Color(0xFFD97706), cardBg, borderColor, itemW),
                  _kpi('On Leave', '$leaveCount', Icons.event_busy_rounded, const Color(0xFF7C3AED), cardBg, borderColor, itemW),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final searchField = TextField(
                controller: _searchCtrl,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search staff by name, code, phone, designation...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.clear_rounded, size: 18), onPressed: () { _searchCtrl.clear(); _fetchServerStaff(); })
                      : null,
                  filled: true,
                  fillColor: cardBg,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                ),
              );
              InputDecoration ddDec() => InputDecoration(
                    filled: true,
                    fillColor: cardBg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderColor)),
                  );
              final deptDd = DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _deptFilter,
                decoration: ddDec(),
                items: allDepts.map((d) => DropdownMenuItem(value: d, child: Text('Dept: $d', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) { if (v != null) { setState(() { _deptFilter = v; _desigFilter = 'All'; }); _fetchServerStaff(); } },
              );
              final roleDd = DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _desigFilter,
                decoration: ddDec(),
                items: desigs.map((d) => DropdownMenuItem(value: d, child: Text('Role: $d', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) { if (v != null) { setState(() => _desigFilter = v); _fetchServerStaff(); } },
              );
              final statusDd = DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _statusFilter,
                decoration: ddDec(),
                items: const ['All', 'Free', 'Assigned', 'Working', 'OnLeave'].map((s) => DropdownMenuItem(value: s, child: Text('Status: $s', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) { if (v != null) { setState(() => _statusFilter = v); _fetchServerStaff(); } },
              );
              final genderDd = DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _genderFilter,
                decoration: ddDec(),
                items: const ['All', 'Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text('Gender: $g', overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) { if (v != null) { setState(() => _genderFilter = v); _fetchServerStaff(); } },
              );

              if (c.maxWidth >= 960) {
                return Row(
                  children: [
                    Expanded(flex: 3, child: searchField),
                    const SizedBox(width: 8),
                    Expanded(flex: 1, child: deptDd),
                    const SizedBox(width: 8),
                    Expanded(flex: 1, child: roleDd),
                    const SizedBox(width: 8),
                    Expanded(flex: 1, child: statusDd),
                    const SizedBox(width: 8),
                    Expanded(flex: 1, child: genderDd),
                  ],
                );
              }
              return Column(
                children: [
                  searchField,
                  const SizedBox(height: 10),
                  Row(children: [Expanded(child: deptDd), const SizedBox(width: 8), Expanded(child: roleDd)]),
                  const SizedBox(height: 8),
                  Row(children: [Expanded(child: statusDd), const SizedBox(width: 8), Expanded(child: genderDd)]),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          if (_loading)
            const AppCardGridSkeleton(count: 6, cardHeight: 220, hasImage: false)
          else if (_staff.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
              child: const Center(child: Text('No staff members found for the current search/filters.')),
            )
          else
            LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final cols = w >= 1080 ? 3 : (w >= 680 ? 2 : 1);
                final cardW = (w - 14 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: _staff.map((s) => SizedBox(
                        width: cardW,
                        child: EmployeeCard(
                          staff: s,
                          hrState: hrState,
                          cardBg: cardBg,
                          borderColor: borderColor,
                          isDark: isDark,
                          onTap: () => showStaffDetailPanel(
                            context: context,
                            staff: s,
                            propertyId: _propertyId,
                            canManage: true,
                            onEdit: () => _openEditStaffDialog(s),
                            onUpdated: _fetchServerStaff,
                          ),
                        ),
                      )).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _kpi(String label, String val, IconData icon, Color color, Color cardBg, Color borderColor, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(val, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)), Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)))])),
        ],
      ),
    );
  }
}
