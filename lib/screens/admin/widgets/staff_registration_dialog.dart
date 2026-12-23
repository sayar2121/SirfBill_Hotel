import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../models/staff_hr_models.dart';
import '../services/staff_hr_service.dart';

class StaffRegistrationDialog extends StatefulWidget {
  final String propertyId;
  final List<Map<String, dynamic>> buildings;
  final StaffMember? existing;
  final VoidCallback onSaved;

  const StaffRegistrationDialog({
    super.key,
    required this.propertyId,
    required this.buildings,
    this.existing,
    required this.onSaved,
  });

  @override
  State<StaffRegistrationDialog> createState() => _StaffRegistrationDialogState();
}

class _StaffRegistrationDialogState extends State<StaffRegistrationDialog> {
  static const _departments = ['Housekeeping', 'Front Desk', 'Accounts', 'Inventory', 'Banquet', 'Maintenance'];

  static const Map<String, List<String>> _designationsByDept = {
    'Housekeeping': ['Room Attendant', 'Housekeeping Supervisor', 'Linen Keeper', 'Public Area Cleaner', 'Laundry Staff'],
    'Front Desk': ['Front Desk Officer', 'Receptionist', 'Night Auditor', 'Concierge', 'Bellboy', 'Front Office Manager'],
    'Accounts': ['Accountant', 'Billing Executive', 'Finance Manager', 'Audit Clerk'],
    'Inventory': ['Storekeeper', 'Purchase Officer', 'Inventory Manager'],
    'Banquet': ['Banquet Coordinator', 'Event Manager', 'Banquet Supervisor', 'Steward'],
    'Maintenance': ['Electrician', 'Plumber', 'HVAC / AC Technician', 'Carpenter', 'Maintenance Supervisor'],
  };

  static const Map<String, List<String>> _permissionsByDept = {
    'Housekeeping': ['housekeeping_tasks', 'supervisor_inspection', 'linen_minibar', 'lost_and_found', 'damage_reporting'],
    'Front Desk': ['reservations', 'check_in_out', 'room_assignment', 'guest_crm', 'billing_folios', 'banquet_bookings'],
    'Accounts': ['billing_folios', 'payroll_manage', 'expenses_ledger', 'gst_reports', 'salary_advances'],
    'Inventory': ['inventory_stock', 'purchase_orders', 'linen_inventory', 'vendor_manage'],
    'Banquet': ['banquet_bookings', 'banquet_halls_view', 'packages_rentals', 'event_settlement'],
    'Maintenance': ['maintenance_tickets', 'room_blocking', 'damage_reporting', 'equipment_service'],
  };

  Set<String> _defaultPermsFor(String dept, String desig) {
    final all = _permissionsByDept[dept] ?? const [];
    final lowerD = desig.toLowerCase();
    if (lowerD.contains('supervisor') || lowerD.contains('manager')) return all.toSet();
    return all.take(3).toSet();
  }

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController(text: '15000');
  final _emergencyCtrl = TextEditingController();
  final _idNumCtrl = TextEditingController();
  final _joiningCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  String _department = 'Housekeeping';
  String _designation = 'Room Attendant';
  String _employmentType = 'Full-Time';
  String _idProofType = 'Aadhaar';
  String _gender = 'Male';
  String _workStatus = 'Free';
  String _buildingId = '';
  bool _isActive = true;
  late Set<String> _permissions;
  Uint8List? _photoBytes;
  String? _photoName;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.fullName;
      _phoneCtrl.text = e.phone;
      _emailCtrl.text = e.email;
      _salaryCtrl.text = e.baseSalary.toStringAsFixed(0);
      _emergencyCtrl.text = e.emergencyContact;
      _idNumCtrl.text = e.idProofNumber;
      if ((e.joinedDate ?? '').isNotEmpty) _joiningCtrl.text = e.joinedDate!.split('T').first;
      _department = _departments.contains(e.department) ? e.department : 'Housekeeping';
      final deptDesigs = _designationsByDept[_department] ?? const ['Staff'];
      _designation = deptDesigs.contains(e.designation) ? e.designation : deptDesigs.first;
      _employmentType = ['Full-Time', 'Part-Time', 'Contract'].contains(e.employmentType) ? e.employmentType : 'Full-Time';
      _idProofType = ['Aadhaar', 'PAN', 'Passport', 'Driving License', 'Voter ID'].contains(e.idProofType) ? e.idProofType : 'Aadhaar';
      _gender = ['Male', 'Female', 'Other'].contains(e.gender) ? e.gender : 'Male';
      _workStatus = ['Free', 'Assigned', 'Working', 'OnLeave', 'OffDuty'].contains(e.workStatus) ? e.workStatus : 'Free';
      _buildingId = e.buildingId;
      _isActive = e.isActive;
      _permissions = e.permissions.toSet();
    } else {
      _permissions = _defaultPermsFor(_department, _designation);
      if (widget.buildings.isNotEmpty) _buildingId = (widget.buildings.first['id'] ?? '').toString();
    }
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _phoneCtrl, _emailCtrl, _salaryCtrl, _emergencyCtrl, _idNumCtrl, _joiningCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (res != null && res.files.isNotEmpty && res.files.first.bytes != null) {
      setState(() {
        _photoBytes = res.files.first.bytes;
        _photoName = res.files.first.name;
      });
    }
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Full Name and Phone are required.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      final payload = {
        'property_id': widget.propertyId,
        'full_name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        if (_emailCtrl.text.trim().isNotEmpty) 'email': _emailCtrl.text.trim(),
        'department': _department,
        'designation': _designation,
        if (_buildingId.isNotEmpty) 'building_id': _buildingId,
        'base_salary': double.tryParse(_salaryCtrl.text.trim()) ?? 0,
        'employment_type': _employmentType,
        'joining_date': _joiningCtrl.text.trim(),
        if (_emergencyCtrl.text.trim().isNotEmpty) 'emergency_contact': _emergencyCtrl.text.trim(),
        'id_proof_type': _idProofType,
        if (_idNumCtrl.text.trim().isNotEmpty) 'id_proof_number': _idNumCtrl.text.trim(),
        'gender': _gender,
        'work_status': _workStatus,
        'permissions': _permissions.toList(),
        'is_active': _isActive,
      };
      final saved = widget.existing == null
          ? await StaffHrService.createStaff(payload)
          : await StaffHrService.updateStaff(widget.existing!.id, payload);
      if (_photoBytes != null && _photoName != null && saved.id.isNotEmpty) {
        try { await StaffHrService.uploadPhoto(saved.id, _photoBytes!, _photoName!); } catch (_) {}
      }
      if (!mounted) return;
      widget.onSaved();
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() { _saving = false; _error = StaffHrService.extractErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final existingPhoto = widget.existing?.fullPhotoUrl ?? '';
    return AlertDialog(
      title: Text(widget.existing == null ? 'Register Staff Member' : 'Edit Staff Profile'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: _photoBytes != null
                        ? MemoryImage(_photoBytes!)
                        : (existingPhoto.isNotEmpty ? NetworkImage(existingPhoto) as ImageProvider : null),
                    child: (_photoBytes == null && existingPhoto.isEmpty) ? const Icon(Icons.person_rounded) : null,
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(onPressed: _pickPhoto, icon: const Icon(Icons.photo_camera_outlined, size: 16), label: Text(_photoName ?? 'Upload Profile Photo')),
                ],
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *', isDense: true, border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *', isDense: true, border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', isDense: true, border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _salaryCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Base Salary (₹)', isDense: true, border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _department,
                    decoration: const InputDecoration(labelText: 'Department', isDense: true, border: OutlineInputBorder()),
                    items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _department = v;
                          final list = _designationsByDept[v] ?? const ['Staff'];
                          _designation = list.first;
                          _permissions = _defaultPermsFor(v, _designation);
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Builder(builder: (_) {
                    final deptDesigs = _designationsByDept[_department] ?? const ['Staff'];
                    final val = deptDesigs.contains(_designation) ? _designation : deptDesigs.first;
                    return DropdownButtonFormField<String>(
                      isExpanded: true,
                      key: ValueKey('desig_$_department'),
                      initialValue: val,
                      decoration: const InputDecoration(labelText: 'Designation', isDense: true, border: OutlineInputBorder()),
                      items: deptDesigs.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _designation = v;
                            _permissions = _defaultPermsFor(_department, v);
                          });
                        }
                      },
                    );
                  }),
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: DropdownButtonFormField<String>(initialValue: _employmentType, decoration: const InputDecoration(labelText: 'Employment Type', isDense: true, border: OutlineInputBorder()), items: const ['Full-Time', 'Part-Time', 'Contract'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) { if (v != null) setState(() => _employmentType = v); })),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _joiningCtrl, decoration: const InputDecoration(labelText: 'Joining Date (YYYY-MM-DD)', isDense: true, border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: DropdownButtonFormField<String>(initialValue: _idProofType, decoration: const InputDecoration(labelText: 'ID Proof Type', isDense: true, border: OutlineInputBorder()), items: const ['Aadhaar', 'PAN', 'Passport', 'Driving License', 'Voter ID'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) { if (v != null) setState(() => _idProofType = v); })),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _idNumCtrl, decoration: const InputDecoration(labelText: 'ID Number', isDense: true, border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: _emergencyCtrl, decoration: const InputDecoration(labelText: 'Emergency Contact', isDense: true, border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: DropdownButtonFormField<String>(isExpanded: true, initialValue: _gender, decoration: const InputDecoration(labelText: 'Gender', isDense: true, border: OutlineInputBorder()), items: const ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) { if (v != null) setState(() => _gender = v); })),
                const SizedBox(width: 10),
                Expanded(child: DropdownButtonFormField<String>(isExpanded: true, initialValue: _workStatus, decoration: const InputDecoration(labelText: 'Work Status', isDense: true, border: OutlineInputBorder()), items: const ['Free', 'Assigned', 'Working', 'OnLeave', 'OffDuty'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) { if (v != null) setState(() => _workStatus = v); })),
              ]),
              if (widget.buildings.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: widget.buildings.any((b) => b['id']?.toString() == _buildingId) ? _buildingId : '',
                  decoration: const InputDecoration(labelText: 'Assigned Building', isDense: true, border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('All Buildings')),
                    ...widget.buildings.map((b) => DropdownMenuItem(value: (b['id'] ?? '').toString(), child: Text((b['name'] ?? '').toString()))),
                  ],
                  onChanged: (v) => setState(() => _buildingId = v ?? ''),
                ),
              ],
              const SizedBox(height: 12),
              Text('User Permissions ($_department)', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: (_permissionsByDept[_department] ?? const <String>[]).map((p) => FilterChip(
                      label: Text(p.replaceAll('_', ' '), style: const TextStyle(fontSize: 11)),
                      selected: _permissions.contains(p),
                      onSelected: (v) => setState(() => v ? _permissions.add(p) : _permissions.remove(p)),
                    )).toList(),
              ),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Active Employee', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
          child: Text(_saving ? 'Saving...' : (widget.existing == null ? 'Register Staff' : 'Save Changes')),
        ),
      ],
    );
  }
}
