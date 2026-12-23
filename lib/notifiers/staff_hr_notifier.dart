import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/admin/models/staff_hr_models.dart';
import '../screens/admin/services/staff_hr_service.dart';

class StaffHrState {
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
  });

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

  Future<void> loadAll() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        state = state.copyWith(loading: false, initialized: true);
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
