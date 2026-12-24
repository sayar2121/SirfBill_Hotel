import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/admin/models/staff_hr_models.dart';
import '../screens/admin/services/staff_hr_service.dart';

class StaffHrState {
  static const String customDesignationsPrefsKey = 'hotel_custom_designations_v1';

  final bool loading;
  final bool initialized;
  final String? error;
  final List<StaffMember> staff;
  final List<StaffShift> shifts;
  final List<StaffAttendance> attendance;
  final List<StaffLeave> leaves;
  final List<PayrollRecord> payroll;
  final List<SalaryAdvance> advances;
  final List<StaffPerformanceItem> performance;
  final List<EmployeeActivityLog> logs;
  final Map<String, List<String>> customDesignationsByDept;

  const StaffHrState({
    this.loading = false,
    this.initialized = false,
    this.error,
    this.staff = const [],
    this.shifts = const [],
    this.attendance = const [],
    this.leaves = const [],
    this.payroll = const [],
    this.advances = const [],
    this.performance = const [],
    this.logs = const [],
    this.customDesignationsByDept = const {},
  });

  List<String> get propertyDepartments {
    final set = <String>{...staffDesignationsByDept.keys, ...customDesignationsByDept.keys};
    for (final s in staff) {
      if (s.department.trim().isNotEmpty) set.add(s.department.trim());
    }
    return set.toList();
  }

  List<String> designationsForDepartment(String department) {
    final result = <String>{};
    if (department == 'All') {
      for (final list in staffDesignationsByDept.values) {
        result.addAll(list);
      }
      for (final list in customDesignationsByDept.values) {
        result.addAll(list);
      }
      for (final s in staff) {
        if (s.designation.trim().isNotEmpty) result.add(s.designation.trim());
      }
    } else {
      result.addAll(staffDesignationsByDept[department] ?? const []);
      result.addAll(customDesignationsByDept[department] ?? const []);
      for (final s in staff) {
        if (s.department.toLowerCase() == department.toLowerCase() && s.designation.trim().isNotEmpty) {
          result.add(s.designation.trim());
        }
      }
    }
    return result.toList();
  }

  StaffHrState copyWith({
    bool? loading,
    bool? initialized,
    String? error,
    bool clearError = false,
    List<StaffMember>? staff,
    List<StaffShift>? shifts,
    List<StaffAttendance>? attendance,
    List<StaffLeave>? leaves,
    List<PayrollRecord>? payroll,
    List<SalaryAdvance>? advances,
    List<StaffPerformanceItem>? performance,
    List<EmployeeActivityLog>? logs,
    Map<String, List<String>>? customDesignationsByDept,
  }) =>
      StaffHrState(
        loading: loading ?? this.loading,
        initialized: initialized ?? this.initialized,
        error: clearError ? null : (error ?? this.error),
        staff: staff ?? this.staff,
        shifts: shifts ?? this.shifts,
        attendance: attendance ?? this.attendance,
        leaves: leaves ?? this.leaves,
        payroll: payroll ?? this.payroll,
        advances: advances ?? this.advances,
        performance: performance ?? this.performance,
        logs: logs ?? this.logs,
        customDesignationsByDept: customDesignationsByDept ?? this.customDesignationsByDept,
      );
}

class StaffHrNotifier extends Notifier<StaffHrState> {
  Future<void>? _inFlight;

  @override
  StaffHrState build() => const StaffHrState();

  Future<void> ensureLoaded() {
    if (state.initialized && !state.loading) return Future.value();
    return _inFlight ??= loadAll();
  }

  Future<Map<String, List<String>>> _loadCustomDesignations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(StaffHrState.customDesignationsPrefsKey);
      if (raw == null || raw.isEmpty) return const {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final map = <String, List<String>>{};
      decoded.forEach((k, v) {
        if (v is List) {
          map[k.toString()] = v.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
        }
      });
      return map;
    } catch (_) {
      return const {};
    }
  }

  Future<void> addCustomDesignation(String department, String designation) async {
    final trimmed = designation.trim();
    if (trimmed.isEmpty) return;
    final existing = state.designationsForDepartment(department);
    if (existing.any((e) => e.toLowerCase() == trimmed.toLowerCase())) return;
    final updated = Map<String, List<String>>.from(
      state.customDesignationsByDept.map((k, v) => MapEntry(k, List<String>.from(v))),
    );
    final list = updated.putIfAbsent(department, () => []);
    list.add(trimmed);
    state = state.copyWith(customDesignationsByDept: updated);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(StaffHrState.customDesignationsPrefsKey, jsonEncode(updated));
    } catch (_) {}
  }

  Future<void> loadAll() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final customDesigs = await _loadCustomDesignations();
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        state = state.copyWith(loading: false, initialized: true, customDesignationsByDept: customDesigs);
        return;
      }
      final pid = ctx.propertyId;
      final results = await Future.wait([
        StaffHrService.fetchStaff(pid),
        StaffHrService.fetchShifts(pid),
        StaffHrService.fetchAttendance(pid),
        StaffHrService.fetchLeaves(pid),
        StaffHrService.fetchPayroll(pid),
        StaffHrService.fetchAdvances(pid),
        StaffHrService.fetchPerformance(pid),
        StaffHrService.fetchActivityLogs(pid),
      ]);
      state = state.copyWith(
        loading: false,
        initialized: true,
        customDesignationsByDept: customDesigs,
        staff: results[0] as List<StaffMember>,
        shifts: results[1] as List<StaffShift>,
        attendance: results[2] as List<StaffAttendance>,
        leaves: results[3] as List<StaffLeave>,
        payroll: results[4] as List<PayrollRecord>,
        advances: results[5] as List<SalaryAdvance>,
        performance: results[6] as List<StaffPerformanceItem>,
        logs: results[7] as List<EmployeeActivityLog>,
      );
    } catch (e) {
      state = state.copyWith(loading: false, initialized: true, error: StaffHrService.extractErrorMessage(e));
    } finally {
      _inFlight = null;
    }
  }
}
