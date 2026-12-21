import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/hotel_building_model.dart';
import '../services/building_department_users_service.dart';
import '../services/hotel_building_service.dart';

class BuildingDepartmentUsersDialog extends StatefulWidget {
  final HotelBuilding building;

  const BuildingDepartmentUsersDialog({super.key, required this.building});

  @override
  State<BuildingDepartmentUsersDialog> createState() => _BuildingDepartmentUsersDialogState();
}

class _BuildingDepartmentUsersDialogState extends State<BuildingDepartmentUsersDialog> {
  List<DepartmentUserItem> _users = [];
  bool _isLoading = true;
  bool _isBusy = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });
    try {
      final list = await BuildingDepartmentUsersService.fetchDepartmentUsers(widget.building.id);
      if (!mounted) return;
      setState(() {
        _users = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = HotelBuildingService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _runAction(Future<void> Function() action, String successMsg) async {
    setState(() {
      _isBusy = true;
      _errorText = null;
    });
    try {
      await action();
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successMsg)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = HotelBuildingService.extractErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _editUser(DepartmentUserItem user) async {
    final nameCtrl = TextEditingController(text: user.name);
    final passCtrl = TextEditingController();
    bool isActive = user.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Edit ${user.role.replaceAll('_', ' ').toUpperCase()}'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Display Name', isDense: true),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  decoration: const InputDecoration(
                    labelText: 'New Password (optional)',
                    hintText: 'Leave blank to keep current',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active Account', style: TextStyle(fontSize: 13)),
                  value: isActive,
                  onChanged: (v) => setS(() => isActive = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    await _runAction(
      () => BuildingDepartmentUsersService.updateDepartmentUser(
        buildingId: widget.building.id,
        role: user.role,
        name: nameCtrl.text,
        password: passCtrl.text,
        isActive: isActive,
      ),
      'Updated ${user.role} account.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  const Icon(Icons.manage_accounts_rounded, color: Color(0xFF10B981)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Department Users — ${widget.building.name}', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: textPrimary)),
                        Text('Manage logins, reset passwords, recreate or delete roles', style: TextStyle(fontSize: 12, color: textSecondary)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
                ],
              ),
            ),
            Divider(height: 1, color: borderColor),
            if (_errorText != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.3)),
                  ),
                  child: Text(_errorText!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
            Flexible(
              child: _isLoading
                  ? const Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: _users
                            .map((u) => _userCard(u, isDark, borderColor, textPrimary, textSecondary))
                            .toList(),
                      ),
                    ),
            ),
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isBusy
                          ? null
                          : () => _runAction(
                                () => BuildingDepartmentUsersService.recreateMissing(widget.building.id),
                                'Recreated missing department logins.',
                              ),
                      icon: const Icon(Icons.group_add_outlined, size: 16),
                      label: const Text('Recreate Missing'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userCard(
    DepartmentUserItem u,
    bool isDark,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final notCreated = u.status == 'not_created' || u.loginId.isEmpty;
    final statusColor = notCreated
        ? const Color(0xFF64748B)
        : (u.isActive ? const Color(0xFF16A34A) : const Color(0xFFD97706));

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  u.role.replaceAll('_', ' ').toUpperCase(),
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF10B981)),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                child: Text(u.status, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (notCreated)
            Text('User not created yet.', style: TextStyle(fontSize: 12.5, color: textSecondary))
          else ...[
            if (u.name.isNotEmpty) Text('Name: ${u.name}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary)),
            SelectableText(
              'Login ID: ${u.loginId}',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary),
            ),
            Builder(builder: (_) {
              final fallback = widget.building.logins
                  .where((l) => l.loginId == u.loginId || l.role.toLowerCase() == u.role.toLowerCase())
                  .map((l) => l.password)
                  .firstOrNull;
              final effectivePass = (u.password != null && u.password!.isNotEmpty) ? u.password : fallback;
              final hasPass = effectivePass != null && effectivePass.isNotEmpty;
              return SelectableText(
                'Password: ${hasPass ? effectivePass : '•••••••• (click Reset Pass to view/set)'}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: hasPass ? const Color(0xFF16A34A) : textSecondary,
                ),
              );
            }),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (!notCreated) ...[
                OutlinedButton.icon(
                  onPressed: _isBusy ? null : () => _editUser(u),
                  icon: const Icon(Icons.edit_outlined, size: 14),
                  label: const Text('Edit', style: TextStyle(fontSize: 11.5)),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _runAction(
                            () => BuildingDepartmentUsersService.resetPassword(buildingId: widget.building.id, role: u.role),
                            'Password reset for ${u.role}.',
                          ),
                  icon: const Icon(Icons.lock_reset_rounded, size: 14),
                  label: const Text('Reset Pass', style: TextStyle(fontSize: 11.5)),
                ),
                if (u.password != null && u.password!.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: 'Login ID: ${u.loginId}\nPassword: ${u.password}'));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copied ${u.role} login')));
                    },
                    icon: const Icon(Icons.copy_rounded, size: 14),
                    label: const Text('Copy', style: TextStyle(fontSize: 11.5)),
                  ),
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _runAction(
                            () => BuildingDepartmentUsersService.deleteDepartmentUser(buildingId: widget.building.id, role: u.role),
                            'Deleted ${u.role} user.',
                          ),
                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                  icon: const Icon(Icons.delete_outline_rounded, size: 14),
                  label: const Text('Delete', style: TextStyle(fontSize: 11.5)),
                ),
              ],
              OutlinedButton.icon(
                onPressed: _isBusy
                    ? null
                    : () => _runAction(
                          () => BuildingDepartmentUsersService.recreateSingle(buildingId: widget.building.id, role: u.role),
                          'Recreated ${u.role} user.',
                        ),
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: Text(notCreated ? 'Create' : 'Recreate', style: const TextStyle(fontSize: 11.5)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
