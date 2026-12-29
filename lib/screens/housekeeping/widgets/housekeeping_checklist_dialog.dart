import 'package:material_ui/material_ui.dart';
import '../models/housekeeping_models.dart';
import '../services/housekeeping_service.dart';

/// Functional cleaning checklist dialog: starts all items unchecked, supports Check All, Front Desk note, and persists to backend.
Future<void> showHousekeepingChecklistDialog(
  BuildContext context, {
  required String propertyId,
  required HousekeepingRoomRow room,
  required String cleaningType,
  required String? assignedStaff,
  required VoidCallback onSaved,
}) async {
  const defaultKeys = [
    'Bed & Linen Changed',
    'Bathroom Sanitized',
    'Minibar Checked',
    'Towels & Toiletries',
    'Floor Mopped',
    'No Damage Found',
  ];

  final tasks = await HousekeepingService.fetchTasks(propertyId);
  if (!context.mounted) return;

  final existingTask = tasks.where((t) {
    final st = (t['status'] ?? '').toString().toLowerCase();
    return (t['room_id']?.toString() == room.id || t['room_number']?.toString() == room.roomNumber) &&
        st != 'available' &&
        st != 'clean' &&
        st != 'completed';
  }).firstOrNull;

  final savedChecks = existingTask?['checklist'] is Map ? Map<String, dynamic>.from(existingTask!['checklist'] as Map) : const <String, dynamic>{};
  final checks = <String, bool>{
    for (final k in defaultKeys) k: savedChecks[k] == true,
  };
  final noteCtrl = TextEditingController(text: (existingTask?['front_desk_note'] ?? existingTask?['notes'] ?? '').toString());
  bool saving = false;
  String? err;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final allChecked = checks.values.every((v) => v);
        final checkedCount = checks.values.where((v) => v).length;

        return AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(
                  'Cleaning Checklist — Room ${room.roomNumber}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () => setS(() {
                  final next = !allChecked;
                  for (final k in checks.keys) {
                    checks[k] = next;
                  }
                }),
                child: Text(allChecked ? 'Uncheck All' : 'Check All', style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (err != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
                    ),
                  Text(
                    '$checkedCount / ${checks.length} completed',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 6),
                  ...checks.keys.map((k) => CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: checks[k],
                        activeColor: const Color(0xFF16A34A),
                        title: Text(k, style: const TextStyle(fontSize: 13)),
                        onChanged: (v) => setS(() => checks[k] = v ?? false),
                      )),
                  const Divider(height: 18),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Note for Front Desk / Reservation Officer',
                      hintText: 'e.g. Missing 2 towels, minibar consumed, or minor damage...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      setS(() { saving = true; err = null; });
                      try {
                        final note = noteCtrl.text.trim();
                        final taskId = existingTask?['id']?.toString() ?? '';
                        if (taskId.isNotEmpty) {
                          await HousekeepingService.updateTaskStatus(taskId, {
                            'status': room.status,
                            'checklist': checks,
                            if (note.isNotEmpty) 'front_desk_note': note,
                            if (note.isNotEmpty) 'notes': note,
                          });
                        } else {
                          final apiType = switch (cleaningType) {
                            'Stayover Cleaning' => 'Stayover',
                            'Deep Cleaning' => 'DeepClean',
                            _ => 'Checkout',
                          };
                          await HousekeepingService.createTask({
                            'property_id': propertyId,
                            'room_id': room.id,
                            'room_number': room.roomNumber,
                            'cleaning_type': apiType,
                            'assigned_staff': assignedStaff ?? 'Unassigned',
                            'status': room.status,
                            'checklist': checks,
                            if (note.isNotEmpty) 'front_desk_note': note,
                            if (note.isNotEmpty) 'notes': note,
                          });
                        }
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Checklist saved for Room ${room.roomNumber}.')),
                        );
                        onSaved();
                      } catch (e) {
                        setS(() { saving = false; err = e.toString(); });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save Checklist'),
            ),
          ],
        );
      },
    ),
  );
  noteCtrl.dispose();
}
