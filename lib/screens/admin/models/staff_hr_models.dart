import '../../../config/api_constants.dart';

const Map<String, List<String>> staffDesignationsByDept = {
  'Housekeeping': ['Room Attendant', 'Housekeeping Supervisor', 'Linen Keeper', 'Public Area Cleaner', 'Laundry Staff'],
  'Front Desk': ['Front Desk Officer', 'Receptionist', 'Night Auditor', 'Concierge', 'Bellboy', 'Front Office Manager'],
  'Accounts': ['Accountant', 'Billing Executive', 'Finance Manager', 'Audit Clerk'],
  'Inventory': ['Storekeeper', 'Purchase Officer', 'Inventory Manager'],
  'Banquet': ['Banquet Coordinator', 'Event Manager', 'Banquet Supervisor', 'Steward'],
  'Maintenance': ['Electrician', 'Plumber', 'HVAC / AC Technician', 'Carpenter', 'Maintenance Supervisor'],
};

class StaffMember {
  final String id;
  final String employeeCode;
  final String fullName;
  final String phone;
  final String email;
  final String department;
  final String designation;
  final String buildingId;
  final String buildingName;
  final String role;
  final double baseSalary;
  final List<String> permissions;
  final bool isActive;
  final String? joinedDate;
  final String? profilePhotoUrl;
  final String employmentType;
  final String emergencyContact;
  final String idProofType;
  final String idProofNumber;
  final String gender;
  final String workStatus; // Free, Assigned, Working, OnLeave, OffDuty
  final String? currentAssignmentType; // Room, Hall, Banquet
  final String? currentAssignmentLabel;
  final double rating;
  final String performanceNotes;

  const StaffMember({
    required this.id,
    this.employeeCode = '',
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.department = 'Housekeeping',
    this.designation = 'Room Attendant',
    this.buildingId = '',
    this.buildingName = '',
    this.role = 'housekeeping',
    this.baseSalary = 0,
    this.permissions = const [],
    this.isActive = true,
    this.joinedDate,
    this.profilePhotoUrl,
    this.employmentType = 'Full-Time',
    this.emergencyContact = '',
    this.idProofType = '',
    this.idProofNumber = '',
    this.gender = 'Male',
    this.workStatus = 'Free',
    this.currentAssignmentType,
    this.currentAssignmentLabel,
    this.rating = 5.0,
    this.performanceNotes = '',
  });

  String get fullPhotoUrl {
    final p = (profilePhotoUrl ?? '').trim();
    if (p.isEmpty) return '';
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    return '$base${p.startsWith('/') ? p : '/$p'}';
  }

  factory StaffMember.fromJson(Map<String, dynamic> j) => StaffMember(
        id: (j['id'] ?? '').toString(),
        employeeCode: (j['employee_code'] ?? '').toString(),
        fullName: (j['full_name'] ?? j['name'] ?? '').toString(),
        phone: (j['phone'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        department: (j['department'] ?? 'Housekeeping').toString(),
        designation: (j['designation'] ?? 'Staff').toString(),
        buildingId: (j['building_id'] ?? '').toString(),
        buildingName: (j['building_name'] ?? '').toString(),
        role: (j['role'] ?? 'housekeeping').toString(),
        baseSalary: double.tryParse((j['base_salary'] ?? '0').toString()) ?? 0,
        permissions: (j['permissions'] is List)
            ? (j['permissions'] as List).map((e) => e.toString()).toList()
            : const [],
        isActive: j['is_active'] != false,
        joinedDate: (j['joining_date'] ?? j['joined_date'])?.toString(),
        profilePhotoUrl: j['profile_photo_url']?.toString(),
        employmentType: (j['employment_type'] ?? 'Full-Time').toString(),
        emergencyContact: (j['emergency_contact'] ?? '').toString(),
        idProofType: (j['id_proof_type'] ?? '').toString(),
        idProofNumber: (j['id_proof_number'] ?? '').toString(),
        gender: (j['gender'] ?? 'Male').toString(),
        workStatus: (j['work_status'] ?? 'Free').toString(),
        currentAssignmentType: j['current_assignment_type']?.toString(),
        currentAssignmentLabel: j['current_assignment_label']?.toString(),
        rating: double.tryParse((j['rating'] ?? '5.0').toString()) ?? 5.0,
        performanceNotes: (j['performance_notes'] ?? '').toString(),
      );
}

class StaffShift {
  final String id;
  final String staffId;
  final String staffName;
  final String department;
  final String shiftName; // Morning, Evening, Night
  final String shiftDate;
  final String startTime;
  final String endTime;
  final String status;

  const StaffShift({
    required this.id,
    required this.staffId,
    required this.staffName,
    this.department = '',
    required this.shiftName,
    required this.shiftDate,
    this.startTime = '08:00',
    this.endTime = '16:00',
    this.status = 'Scheduled',
  });

  factory StaffShift.fromJson(Map<String, dynamic> j) => StaffShift(
        id: (j['id'] ?? '').toString(),
        staffId: (j['staff_id'] ?? '').toString(),
        staffName: (j['staff_name'] ?? '').toString(),
        department: (j['department'] ?? '').toString(),
        shiftName: (j['shift_name'] ?? 'Morning').toString(),
        shiftDate: (j['shift_date'] ?? '').toString(),
        startTime: (j['start_time'] ?? '08:00').toString(),
        endTime: (j['end_time'] ?? '16:00').toString(),
        status: (j['status'] ?? 'Scheduled').toString(),
      );
}

class StaffAttendance {
  final String id;
  final String staffId;
  final String staffName;
  final String date;
  final String status; // Present, Absent, Half-Day, Late
  final String checkInTime;
  final String checkOutTime;

  const StaffAttendance({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.date,
    required this.status,
    this.checkInTime = '',
    this.checkOutTime = '',
  });

  factory StaffAttendance.fromJson(Map<String, dynamic> j) => StaffAttendance(
        id: (j['id'] ?? '').toString(),
        staffId: (j['staff_id'] ?? '').toString(),
        staffName: (j['staff_name'] ?? '').toString(),
        date: (j['date'] ?? '').toString(),
        status: (j['status'] ?? 'Present').toString(),
        checkInTime: (j['check_in_time'] ?? '').toString(),
        checkOutTime: (j['check_out_time'] ?? '').toString(),
      );
}

class StaffLeave {
  final String id;
  final String staffId;
  final String staffName;
  final String leaveType;
  final String startDate;
  final String endDate;
  final String reason;
  final String status; // Pending, Approved, Rejected

  const StaffLeave({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    this.reason = '',
    this.status = 'Pending',
  });

  factory StaffLeave.fromJson(Map<String, dynamic> j) => StaffLeave(
        id: (j['id'] ?? '').toString(),
        staffId: (j['staff_id'] ?? '').toString(),
        staffName: (j['staff_name'] ?? '').toString(),
        leaveType: (j['leave_type'] ?? 'Casual').toString(),
        startDate: (j['start_date'] ?? '').toString(),
        endDate: (j['end_date'] ?? '').toString(),
        reason: (j['reason'] ?? '').toString(),
        status: (j['status'] ?? 'Pending').toString(),
      );
}

class PayrollRecord {
  final String id;
  final String staffId;
  final String staffName;
  final String month;
  final double baseSalary;
  final double advanceDeducted;
  final double netPayable;
  final String status; // Pending, Paid

  const PayrollRecord({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.month,
    required this.baseSalary,
    this.advanceDeducted = 0,
    required this.netPayable,
    this.status = 'Pending',
  });

  factory PayrollRecord.fromJson(Map<String, dynamic> j) => PayrollRecord(
        id: (j['id'] ?? '').toString(),
        staffId: (j['staff_id'] ?? '').toString(),
        staffName: (j['staff_name'] ?? '').toString(),
        month: (j['month'] ?? '').toString(),
        baseSalary: double.tryParse((j['base_salary'] ?? '0').toString()) ?? 0,
        advanceDeducted: double.tryParse((j['advance_deducted'] ?? '0').toString()) ?? 0,
        netPayable: double.tryParse((j['net_salary'] ?? j['net_payable'] ?? '0').toString()) ?? 0,
        status: (j['status'] ?? 'Draft').toString(),
      );
}

class SalaryAdvance {
  final String id;
  final String staffId;
  final String staffName;
  final double amount;
  final String reason;
  final String status; // Pending, Approved, Disbursed

  const SalaryAdvance({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.amount,
    this.reason = '',
    this.status = 'Pending',
  });

  factory SalaryAdvance.fromJson(Map<String, dynamic> j) => SalaryAdvance(
        id: (j['id'] ?? '').toString(),
        staffId: (j['staff_id'] ?? '').toString(),
        staffName: (j['staff_name'] ?? '').toString(),
        amount: double.tryParse((j['amount'] ?? '0').toString()) ?? 0,
        reason: (j['reason'] ?? '').toString(),
        status: (j['status'] ?? 'Pending').toString(),
      );
}

class StaffPerformanceItem {
  final String staffId;
  final String staffName;
  final String department;
  final int tasksCompleted;
  final double inspectionPassRate;
  final double rating;

  const StaffPerformanceItem({
    required this.staffId,
    required this.staffName,
    this.department = '',
    this.tasksCompleted = 0,
    this.inspectionPassRate = 100,
    this.rating = 5.0,
  });

  factory StaffPerformanceItem.fromJson(Map<String, dynamic> j) => StaffPerformanceItem(
        staffId: (j['staff_id'] ?? '').toString(),
        staffName: (j['full_name'] ?? j['staff_name'] ?? '').toString(),
        department: (j['department'] ?? '').toString(),
        tasksCompleted: (j['tasks_completed'] as num?)?.toInt() ?? 0,
        inspectionPassRate: double.tryParse((j['attendance_rate'] ?? j['inspection_pass_rate'] ?? '100').toString()) ?? 100,
        rating: double.tryParse((j['rating'] ?? '5.0').toString()) ?? 5.0,
      );
}

class EmployeeActivityLog {
  final String id;
  final String staffName;
  final String action;
  final String module;
  final String timestamp;

  const EmployeeActivityLog({
    required this.id,
    required this.staffName,
    required this.action,
    this.module = '',
    required this.timestamp,
  });

  factory EmployeeActivityLog.fromJson(Map<String, dynamic> j) => EmployeeActivityLog(
        id: (j['id'] ?? '').toString(),
        staffName: (j['performed_by'] ?? j['staff_name'] ?? 'System').toString(),
        action: (j['details'] ?? j['action'] ?? '').toString(),
        module: (j['module'] ?? '').toString(),
        timestamp: (j['created_at'] ?? j['timestamp'] ?? '').toString(),
      );
}
