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
  static const _designations = ['Room Attendant', 'Housekeeping Supervisor', 'Front Desk Officer', 'Building Manager', 'Accountant', 'Storekeeper'];
  static const _allPermissions = [
    'housekeeping_tasks',
    'supervisor_inspection',
    'linen_minibar',
    'damage_reporting',
    'reservations',
    'check_in_out',
    'billing_folios',
    'staff_hr',
  ];

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController(text: '15000');
  String _department = 'Housekeeping';
  String _designation = 'Room Attendant';
  String _buildingId = '';
  bool _isActive = true;
  late Set<String> _permissions;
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
      _department = _departments.contains(e.department) ? e.department : 'Housekeeping';
      _designation = e.designation;
      _buildingId = e.buildingId;
      _isActive = e.isActive;
      _permissions = e.permissions.toSet();
    } else {
      _permissions = {'housekeeping_tasks', 'linen_minibar'};
      if (widget.buildings.isNotEmpty) _buildingId = (widget.buildings.first['id'] ?? '').toString();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _salaryCtrl.dispose();
    super.dispose();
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
        'permissions': _permissions.toList(),
        'is_active': _isActive,
      };
      if (widget.existing == null) {
        await StaffHrService.createStaff(payload);
      } else {
        await StaffHrService.updateStaff(widget.existing!.id, payload);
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
    return AlertDialog(
      title: Text(widget.existing == null ? 'Register Staff Member' : 'Edit Staff Profile'),
      content: SizedBox(
        width: 520,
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
                  Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *', isDense: true, border: OutlineInputBorder()))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *', isDense: true, border: OutlineInputBorder()))),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', isDense: true, border: OutlineInputBorder()))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: _salaryCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Base Salary (₹)', isDense: true, border: OutlineInputBorder()))),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _department,
                      decoration: const InputDecoration(labelText: 'Department', isDense: true, border: OutlineInputBorder()),
                      items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _department = v); },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _designations.contains(_designation) ? _designation : _designations.first,
                      decoration: const InputDecoration(labelText: 'Designation', isDense: true, border: OutlineInputBorder()),
                      items: _designations.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _designation = v); },
                    ),
                  ),
                ],
              ),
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
              const Text('User Permissions', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _allPermissions.map((p) {
                  final sel = _permissions.contains(p);
                  return FilterChip(
                    label: Text(p.replaceAll('_', ' '), style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    onSelected: (v) => setState(() => v ? _permissions.add(p) : _permissions.remove(p)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active Employee', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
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
