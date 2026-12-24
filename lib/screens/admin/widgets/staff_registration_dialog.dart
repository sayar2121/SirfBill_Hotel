import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../providers/staff_hr_provider.dart';
import '../../../utils/form_validators.dart';
import '../models/staff_hr_models.dart';
import '../services/staff_hr_service.dart';

class StaffRegistrationDialog extends ConsumerStatefulWidget {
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
  ConsumerState<StaffRegistrationDialog> createState() => _StaffRegistrationDialogState();
}

class _StaffRegistrationDialogState extends ConsumerState<StaffRegistrationDialog> {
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

  final _formKey = GlobalKey<FormState>();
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
    Future.microtask(() => ref.read(staffHrProvider.notifier).ensureLoaded());
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.fullName;
      _phoneCtrl.text = e.phone;
      _emailCtrl.text = e.email;
      _salaryCtrl.text = e.baseSalary.toStringAsFixed(0);
      _emergencyCtrl.text = e.emergencyContact;
      _idNumCtrl.text = e.idProofNumber;
      if ((e.joinedDate ?? '').isNotEmpty) _joiningCtrl.text = e.joinedDate!.split('T').first;
      if (e.department.trim().isNotEmpty) _department = e.department.trim();
      if (e.designation.trim().isNotEmpty) _designation = e.designation.trim();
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

  Future<void> _pickJoiningDate() async {
    final initial = DateTime.tryParse(_joiningCtrl.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _joiningCtrl.text = picked.toIso8601String().split('T').first);
    }
  }

  Future<void> _promptAddDesignation() async {
    final ctrl = TextEditingController();
    final created = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Designation ($_department)'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Designation Name *',
            hintText: 'e.g. Executive Housekeeper',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    ctrl.dispose();
    if (created != null && created.isNotEmpty && mounted) {
      await ref.read(staffHrProvider.notifier).addCustomDesignation(_department, created);
      if (!mounted) return;
      setState(() {
        _designation = created;
        _permissions = _defaultPermsFor(_department, created);
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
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
    final hrState = ref.watch(staffHrProvider);
    final departments = <String>{...hrState.propertyDepartments, _department}.toList();
    final deptDesigs = <String>{...hrState.designationsForDepartment(_department), if (_designation.isNotEmpty) _designation}.toList();
    final selectedDesig = deptDesigs.contains(_designation) ? _designation : (deptDesigs.isNotEmpty ? deptDesigs.first : 'Staff');
    final existingPhoto = widget.existing?.fullPhotoUrl ?? '';

    return AlertDialog(
      title: Text(widget.existing == null ? 'Register Staff Member' : 'Edit Staff Profile'),
      content: SizedBox(
        width: 580,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 6),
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
                  Expanded(
                    child: TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full Name *', hintText: 'e.g. Ramesh Kumar', isDense: true, border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Full Name is required' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Phone *', hintText: 'e.g. 9876543210', isDense: true, border: OutlineInputBorder()),
                      validator: FormValidators.phone,
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email', hintText: 'e.g. staff@hotel.com', isDense: true, border: OutlineInputBorder()),
                      validator: FormValidators.email,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _salaryCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Base Salary (₹)', isDense: true, border: OutlineInputBorder()),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _department,
                      decoration: const InputDecoration(labelText: 'Department', isDense: true, border: OutlineInputBorder()),
                      items: departments.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _department = v;
                            final list = hrState.designationsForDepartment(v);
                            _designation = list.isNotEmpty ? list.first : 'Staff';
                            _permissions = _defaultPermsFor(v, _designation);
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            key: ValueKey('desig_${_department}_${deptDesigs.length}_$selectedDesig'),
                            initialValue: selectedDesig,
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
                          ),
                        ),
                        const SizedBox(width: 6),
                        Tooltip(
                          message: 'Create new designation for $_department',
                          child: InkWell(
                            onTap: _promptAddDesignation,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.add_rounded, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: DropdownButtonFormField<String>(initialValue: _employmentType, decoration: const InputDecoration(labelText: 'Employment Type', isDense: true, border: OutlineInputBorder()), items: const ['Full-Time', 'Part-Time', 'Contract'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) { if (v != null) setState(() => _employmentType = v); })),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _joiningCtrl,
                      readOnly: true,
                      onTap: _pickJoiningDate,
                      decoration: const InputDecoration(
                        labelText: 'Joining Date',
                        hintText: 'Select joining date',
                        isDense: true,
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today_rounded, size: 17),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: DropdownButtonFormField<String>(initialValue: _idProofType, decoration: const InputDecoration(labelText: 'ID Proof Type', isDense: true, border: OutlineInputBorder()), items: const ['Aadhaar', 'PAN', 'Passport', 'Driving License', 'Voter ID'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) { if (v != null) setState(() => _idProofType = v); })),
                  const SizedBox(width: 10),
                  Expanded(child: TextFormField(controller: _idNumCtrl, decoration: const InputDecoration(labelText: 'ID Number', hintText: 'e.g. 1234 5678 9012', isDense: true, border: OutlineInputBorder()))),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _emergencyCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Emergency Contact', hintText: 'e.g. 9876543210', isDense: true, border: OutlineInputBorder()),
                      validator: (v) => FormValidators.phone(v, required: false),
                    ),
                  ),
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
