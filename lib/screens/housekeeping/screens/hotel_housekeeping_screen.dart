import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../config/api_client.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../front_desk/services/hotel_floor_room_service.dart';
import '../models/housekeeping_models.dart';
import '../services/housekeeping_service.dart';
import '../widgets/housekeeping_kpi_strip.dart';
import '../widgets/housekeeping_operations_tabs.dart';
import '../widgets/housekeeping_staff_directory_tab.dart';

class HotelHousekeepingScreen extends ConsumerStatefulWidget {
  const HotelHousekeepingScreen({super.key});

  @override
  ConsumerState<HotelHousekeepingScreen> createState() => _HotelHousekeepingScreenState();
}

class _HotelHousekeepingScreenState extends ConsumerState<HotelHousekeepingScreen> {
  int _mainTab = 0;
  String _filter = 'All';
  bool _loading = true;
  String? _error;
  String _propertyId = '';
  List<HousekeepingRoomRow> _rooms = const [];
  final Map<String, String> _assignedStaff = {};
  final Map<String, String> _assignedStaffId = {};
  final Map<String, String> _cleaningType = {};

  static const _workflow = ['Check-Out', 'Dirty', 'Assigned', 'Cleaning', 'Inspection', 'Clean', 'Available'];
  static const _filters = ['All', 'Dirty', 'Dirty • Reserved', 'Assigned', 'Cleaning', 'Inspection', 'Reserved', 'Available'];
  static const _cleaningTypes = ['Checkout Cleaning', 'Stayover Cleaning', 'Deep Cleaning'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(staffHrProvider.notifier).ensureLoaded();
        _loadRooms();
      }
    });
  }

  Future<void> _loadRooms() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      _propertyId = ctx.propertyId;
      if (ctx.propertyId.isEmpty) {
        if (mounted) setState(() { _rooms = const []; _loading = false; });
        return;
      }
      List<dynamic> rawList = const [];
      try {
        final res = await ApiClient().dio.get('/api/hotel/housekeeping/rooms', queryParameters: {'property_id': ctx.propertyId});
        final data = res.data;
        rawList = data is List ? data : (data is Map && data['rooms'] is List ? data['rooms'] as List : const []);
      } catch (_) {
        rawList = ctx.rooms;
      }

      final parsed = rawList.whereType<Map>().map((m) {
        final map = Map<String, dynamic>.from(m);
        return HousekeepingRoomRow(
          id: (map['id'] ?? '').toString(),
          roomNumber: (map['room_number'] ?? '').toString(),
          categoryName: (map['category_name'] ?? map['bed_config'] ?? 'Room').toString(),
          status: (map['status'] ?? 'Available').toString(),
          isReserved: map['is_reserved'] == true,
          nextReservationDate: map['next_reservation_date']?.toString(),
        );
      }).toList()
        ..sort((a, b) {
          int rank(HousekeepingRoomRow r) {
            final s = r.status.toLowerCase();
            if (s == 'dirty' && r.isReserved) return 0;
            if (s == 'dirty') return 1;
            if (s == 'assigned' || s == 'cleaning' || s == 'inspection') return 2;
            return 3;
          }
          final rCmp = rank(a).compareTo(rank(b));
          return rCmp != 0 ? rCmp : a.roomNumber.compareTo(b.roomNumber);
        });

      if (mounted) setState(() { _rooms = parsed; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  Future<void> _updateRoomStatus(HousekeepingRoomRow r, String nextStatus, {String? staff, String? staffId, String? cleaningType}) async {
    try {
      await HotelFloorRoomService.updateRoomStatus(roomId: r.id, status: nextStatus);
      if (staff != null && staff.isNotEmpty) _assignedStaff[r.id] = staff;
      if (staffId != null && staffId.isNotEmpty) _assignedStaffId[r.id] = staffId;
      if (cleaningType != null && cleaningType.isNotEmpty) _cleaningType[r.id] = cleaningType;
      final rawType = _cleaningType[r.id] ?? 'Checkout Cleaning';
      final apiType = switch (rawType) {
        'Stayover Cleaning' => 'Stayover',
        'Deep Cleaning' => 'DeepClean',
        _ => 'Checkout',
      };
      final effectiveStaffId = staffId ?? _assignedStaffId[r.id];
      await HousekeepingService.assignTask({
        'property_id': _propertyId,
        'room_id': r.id,
        'room_number': r.roomNumber,
        'cleaning_type': apiType,
        'assigned_staff': _assignedStaff[r.id] ?? 'Unassigned',
        if (effectiveStaffId != null && effectiveStaffId.isNotEmpty) 'assigned_to': effectiveStaffId,
        'status': nextStatus,
      });
      ref.read(hotelPropertyContextProvider.notifier).refresh();
      ref.read(staffHrProvider.notifier).loadAll();
      await _loadRooms();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Room ${r.roomNumber} → $nextStatus (Synced to Reception)')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text('Failed: $e')));
    }
  }

  Future<void> _scheduleCleaning(HousekeepingRoomRow r) async {
    final staffList = ref.read(staffHrProvider).staff;
    var deptFilter = 'Housekeeping';
    var desigFilter = 'All';
    var selectedType = _cleaningType[r.id] ?? _cleaningTypes.first;
    String? selectedStaffId;
    final customCtrl = TextEditingController(text: _assignedStaff[r.id] ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final filtered = staffList.where((s) {
            if (deptFilter != 'All' && s.department.toLowerCase() != deptFilter.toLowerCase()) return false;
            if (desigFilter != 'All' && s.designation.toLowerCase() != desigFilter.toLowerCase()) return false;
            return true;
          }).toList();
          final desigs = <String>{'All', ...staffList.map((s) => s.designation).where((d) => d.isNotEmpty)}.toList();
          if (!desigs.contains(desigFilter)) desigFilter = 'All';
          if (selectedStaffId == null && filtered.isNotEmpty) {
            selectedStaffId = filtered.first.id;
            customCtrl.text = filtered.first.fullName;
          }
          return AlertDialog(
            title: Text('Schedule & Assign — Room ${r.roomNumber}'),
            content: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (r.isReserved)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(8)),
                      child: Text('Priority: Reserved for Check-In${r.nextReservationDate != null ? ' on ${r.nextReservationDate}' : ''}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
                    ),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Cleaning Type', border: OutlineInputBorder(), isDense: true),
                    items: _cleaningTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) { if (v != null) setS(() => selectedType = v); },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: deptFilter,
                          decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder(), isDense: true),
                          items: const ['All', 'Housekeeping', 'Front Desk', 'Maintenance'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                          onChanged: (v) { if (v != null) setS(() { deptFilter = v; selectedStaffId = null; }); },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: desigFilter,
                          decoration: const InputDecoration(labelText: 'Designation', border: OutlineInputBorder(), isDense: true),
                          items: desigs.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                          onChanged: (v) { if (v != null) setS(() { desigFilter = v; selectedStaffId = null; }); },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (filtered.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: filtered.any((s) => s.id == selectedStaffId) ? selectedStaffId : filtered.first.id,
                      decoration: const InputDecoration(labelText: 'Assign Staff (Status & Current Room)', border: OutlineInputBorder(), isDense: true),
                      items: filtered.map((s) {
                        final cur = (s.currentAssignmentLabel ?? '').isNotEmpty ? ' • ${s.currentAssignmentLabel}' : '';
                        return DropdownMenuItem(value: s.id, child: Text('${s.fullName} [${s.workStatus}$cur]'));
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          final picked = filtered.where((s) => s.id == v).firstOrNull;
                          setS(() { selectedStaffId = v; if (picked != null) customCtrl.text = picked.fullName; });
                        }
                      },
                    )
                  else
                    TextField(controller: customCtrl, decoration: const InputDecoration(labelText: 'Assign Staff Name', border: OutlineInputBorder(), isDense: true)),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Assign Room')),
            ],
          );
        },
      ),
    );
    final finalStaff = customCtrl.text.trim().isEmpty ? 'Housekeeping Staff' : customCtrl.text.trim();
    customCtrl.dispose();
    if (ok == true) {
      await _updateRoomStatus(r, 'Assigned', staff: finalStaff, staffId: selectedStaffId, cleaningType: selectedType);
    }
  }

  void _openChecklist(HousekeepingRoomRow r) {
    final checks = {'Bed & Linen Changed': true, 'Bathroom Sanitized': true, 'Minibar Checked': false, 'Towels & Toiletries': true, 'Floor Mopped': true, 'No Damage Found': true};
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Cleaning Checklist — Room ${r.roomNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: checks.keys.map((k) => CheckboxListTile(
                    value: checks[k],
                    activeColor: const Color(0xFF16A34A),
                    title: Text(k, style: const TextStyle(fontSize: 13)),
                    onChanged: (v) => setS(() => checks[k] = v ?? false),
                  )).toList(),
            ),
          ),
          actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final filtered = _rooms.where((r) {
      final st = r.status.toLowerCase();
      return switch (_filter) {
        'Dirty' => st == 'dirty',
        'Dirty • Reserved' => st == 'dirty' && r.isReserved,
        'Assigned' => st == 'assigned',
        'Cleaning' => st == 'cleaning',
        'Inspection' => st == 'inspection',
        'Reserved' => st == 'reserved' || r.isReserved,
        'Available' => st == 'available' && !r.isReserved,
        _ => true,
      };
    }).toList();

    final dirtyCount = _rooms.where((r) => r.status.toLowerCase() == 'dirty').length;
    final inProgressCount = _rooms.where((r) => ['assigned', 'cleaning'].contains(r.status.toLowerCase())).length;
    final inspectionCount = _rooms.where((r) => r.status.toLowerCase() == 'inspection').length;
    final readyCount = _rooms.where((r) => ['available', 'clean', 'reserved'].contains(r.status.toLowerCase())).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          HousekeepingKpiStrip(dirtyCount: dirtyCount, inProgressCount: inProgressCount, inspectionCount: inspectionCount, readyCount: readyCount, cardBg: cardBg, isDark: isDark),
          const SizedBox(height: 14),
          _buildWorkflowBar(cardBg, borderColor),
          const SizedBox(height: 14),
          _buildMainTabs(cardBg, borderColor, isDark),
          const SizedBox(height: 14),
          if (_mainTab == 0)
            _buildScheduleTable(filtered, cardBg, borderColor, isDark)
          else if (_mainTab == 1)
            HousekeepingLinenMinibarTab(propertyId: _propertyId, cardBg: cardBg, borderColor: borderColor, isDark: isDark)
          else if (_mainTab == 2)
            HousekeepingLostAndDamageTab(propertyId: _propertyId, cardBg: cardBg, borderColor: borderColor)
          else
            HousekeepingStaffDirectoryTab(cardBg: cardBg, borderColor: borderColor, isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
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
                child: const Icon(Icons.cleaning_services_rounded, size: 22, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Housekeeping & Room Cleaning Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('Checkout, stayover & deep cleaning, staff assignment & supervisor inspection', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
            ],
          ),
          OutlinedButton.icon(onPressed: _loading ? null : _loadRooms, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
        ],
      ),
    );
  }

  Widget _buildWorkflowBar(Color cardBg, Color borderColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Workflow:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ..._workflow.map((stage) {
            final c = _statusColor(stage);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                  child: Text(stage, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
                ),
                if (stage != 'Available') const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.arrow_forward_rounded, size: 13, color: Color(0xFF94A3B8))),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMainTabs(Color cardBg, Color borderColor, bool isDark) {
    const tabs = ['Daily Schedule & Tasks', 'Linen & Minibar', 'Lost & Found & Damage', 'Staff Directory & Status'];
    return Wrap(spacing: 6, children: List.generate(tabs.length, (i) => ChoiceChip(
      label: Text(tabs[i], style: TextStyle(fontSize: 12, color: _mainTab == i ? Colors.white : null)),
      selected: _mainTab == i,
      selectedColor: const Color(0xFF0F172A),
      onSelected: (_) => setState(() => _mainTab = i),
    )));
  }

  Widget _buildScheduleTable(List<HousekeepingRoomRow> items, Color cardBg, Color borderColor, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _filters.map((s) {
              final sel = _filter == s;
              return ChoiceChip(
                label: Text(s, style: TextStyle(fontSize: 11.5, color: sel ? Colors.white : null)),
                selected: sel,
                selectedColor: const Color(0xFF0F172A),
                onSelected: (_) => setState(() => _filter = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Padding(padding: const EdgeInsets.all(16), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))))
          else if (items.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No rooms match this filter.')))
          else
            LayoutBuilder(
              builder: (context, tableConstraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: tableConstraints.maxWidth),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('ROOM')),
                  DataColumn(label: Text('CLEANING TYPE')),
                  DataColumn(label: Text('STAFF')),
                  DataColumn(label: Text('STATUS')),
                  DataColumn(label: Text('CHECKLIST')),
                  DataColumn(label: Text('WORKFLOW ACTION')),
                ],
                rows: items.map((r) {
                  final st = r.status.toLowerCase();
                  final color = _statusColor(r.status);
                  final readyTarget = r.isReserved ? 'Reserved' : 'Available';
                  return DataRow(cells: [
                    DataCell(Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Room ${r.roomNumber} (${r.categoryName})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                        if (r.isReserved)
                          Text('Reserved${r.nextReservationDate != null ? ' • Check-In ${r.nextReservationDate}' : ''}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
                      ],
                    )),
                    DataCell(Text(_cleaningType[r.id] ?? 'Checkout Cleaning', style: const TextStyle(fontSize: 12))),
                    DataCell(Text(_assignedStaff[r.id] ?? 'Unassigned', style: const TextStyle(fontSize: 12))),
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                      child: Text(r.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
                    )),
                    DataCell(OutlinedButton.icon(onPressed: () => _openChecklist(r), icon: const Icon(Icons.checklist_rounded, size: 14), label: const Text('Checklist', style: TextStyle(fontSize: 11)))),
                    DataCell(_workflowAction(r, st, readyTarget)),
                  ]);
                }).toList(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _workflowAction(HousekeepingRoomRow r, String st, String readyTarget) {
    if (st == 'dirty') {
      return ElevatedButton(onPressed: () => _scheduleCleaning(r), child: const Text('Assign Staff', style: TextStyle(fontSize: 11.5)));
    }
    if (st == 'assigned') {
      return ElevatedButton(onPressed: () => _updateRoomStatus(r, 'Cleaning'), child: const Text('Start Cleaning', style: TextStyle(fontSize: 11.5)));
    }
    if (st == 'cleaning') {
      return ElevatedButton(onPressed: () => _updateRoomStatus(r, 'Inspection'), child: const Text('Send to Inspection', style: TextStyle(fontSize: 11.5)));
    }
    if (st == 'inspection') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: () => _updateRoomStatus(r, 'Clean'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
            child: const Text('Approve (Clean)', style: TextStyle(fontSize: 11)),
          ),
          const SizedBox(width: 6),
          OutlinedButton(onPressed: () => _updateRoomStatus(r, 'Cleaning'), child: const Text('Reject', style: TextStyle(fontSize: 11))),
        ],
      );
    }
    if (st == 'clean') {
      return ElevatedButton(
        onPressed: () => _updateRoomStatus(r, readyTarget),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
        child: Text('Mark $readyTarget', style: const TextStyle(fontSize: 11.5)),
      );
    }
    return Text(r.isReserved ? 'Reserved for Check-In' : 'Ready', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16A34A)));
  }

  Color _statusColor(String s) => switch (s.toLowerCase()) {
        'dirty' => const Color(0xFFDC2626),
        'assigned' => const Color(0xFF2563EB),
        'cleaning' => const Color(0xFFD97706),
        'inspection' || 'reserved' => const Color(0xFF7C3AED),
        'clean' || 'available' => const Color(0xFF16A34A),
        _ => const Color(0xFF64748B),
      };
}
