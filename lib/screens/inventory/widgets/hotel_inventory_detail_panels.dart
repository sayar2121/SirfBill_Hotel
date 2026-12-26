import 'package:material_ui/material_ui.dart';
import '../../../notifiers/hotel_inventory_notifier.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/hotel_inventory_models.dart';
import '../services/hotel_inventory_service.dart';
import 'hotel_inventory_dialogs.dart';

Future<void> showInventoryItemDetailPanel(
  BuildContext context, {
  required InventoryItem item,
  required String propertyId,
  required HotelInventoryState state,
  required VoidCallback onMutated,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Inventory Item Details',
    desktopWidth: 440,
    child: _InventoryItemDetailPanel(
      item: item,
      propertyId: propertyId,
      state: state,
      onMutated: onMutated,
    ),
  );
}

Future<void> showInventoryStoreDetailPanel(
  BuildContext context, {
  required InventoryStore store,
  required VoidCallback onMutated,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Store Details',
    desktopWidth: 440,
    child: _InventoryStoreDetailPanel(store: store, onMutated: onMutated),
  );
}

Future<void> showInventoryUnitDetailPanel(
  BuildContext context, {
  required InventoryUnit unit,
  required String propertyId,
  required VoidCallback onMutated,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Unit Details',
    desktopWidth: 420,
    child: _InventoryUnitDetailPanel(unit: unit, propertyId: propertyId, onMutated: onMutated),
  );
}

class _InventoryItemDetailPanel extends StatelessWidget {
  final InventoryItem item;
  final String propertyId;
  final HotelInventoryState state;
  final VoidCallback onMutated;

  const _InventoryItemDetailPanel({
    required this.item,
    required this.propertyId,
    required this.state,
    required this.onMutated,
  });

  Color _accent(String st) {
    final l = st.toLowerCase();
    if (l.contains('out')) return const Color(0xFFDC2626);
    if (l.contains('low')) return const Color(0xFFD97706);
    return const Color(0xFF16A34A);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final accent = _accent(item.status);

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            DetailPanelHeader(
              title: item.name,
              subtitle: '${item.itemCode} • ${item.status}',
              icon: Icons.inventory_2_rounded,
              accent: accent,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.fullPhotoUrl.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(item.fullPhotoUrl, height: 150, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if ((item.buildingName ?? '').isNotEmpty) _kv('Building', item.buildingName!, textPrimary, textSecondary),
                    _kv('Store', item.storeName, textPrimary, textSecondary),
                    _kv('Department', item.department, textPrimary, textSecondary),
                    _kv('Category', item.category, textPrimary, textSecondary),
                    if ((item.vendorName ?? '').isNotEmpty) _kv('Supplier', item.vendorName!, textPrimary, textSecondary),
                    _kv('Unit', item.unit, textPrimary, textSecondary),
                    _kv('Current Stock', '${item.currentStock.toStringAsFixed(0)} ${item.unit}', textPrimary, textSecondary),
                    _kv('Minimum Stock', '${item.minStock.toStringAsFixed(0)} ${item.unit}', textPrimary, textSecondary),
                    if (item.reorderQty > 0) _kv('Reorder Qty', '${item.reorderQty.toStringAsFixed(0)} ${item.unit}', textPrimary, textSecondary),
                    _kv('Unit Cost', '₹${item.unitCost.toStringAsFixed(2)}', textPrimary, textSecondary),
                    if (item.gstRate > 0) _kv('GST Rate', '${item.gstRate.toStringAsFixed(1)}%', textPrimary, textSecondary),
                    if ((item.hsnCode ?? '').isNotEmpty) _kv('HSN / SAC', item.hsnCode!, textPrimary, textSecondary),
                    if ((item.storageLocation ?? '').isNotEmpty) _kv('Rack / Bin', item.storageLocation!, textPrimary, textSecondary),
                    _kv('Total Valuation', '₹${item.valuation.toStringAsFixed(2)}', textPrimary, textSecondary),
                    _kv('Batch Number', item.batchNumber ?? 'N/A', textPrimary, textSecondary),
                    _kv('Expiry Date', item.expiryDate ?? 'N/A', textPrimary, textSecondary),
                    if ((item.notes ?? '').isNotEmpty) _kv('Notes', item.notes!, textPrimary, textSecondary),
                    _kv('Active', item.isActive ? 'Yes' : 'No', textPrimary, textSecondary),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await HotelInventoryService.deleteItem(item.id);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      onMutated();
                    },
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                    icon: const Icon(Icons.delete_outline_rounded, size: 17),
                    label: const Text('Delete'),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      await HotelInventoryDialogs.showItemDialog(
                        context,
                        propertyId: propertyId,
                        state: state,
                        existing: item,
                        onSaved: onMutated,
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Item'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryStoreDetailPanel extends StatefulWidget {
  final InventoryStore store;
  final VoidCallback onMutated;

  const _InventoryStoreDetailPanel({required this.store, required this.onMutated});

  @override
  State<_InventoryStoreDetailPanel> createState() => _InventoryStoreDetailPanelState();
}

class _InventoryStoreDetailPanelState extends State<_InventoryStoreDetailPanel> {
  bool _editing = false;
  bool _saving = false;
  String? _error;
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.store.name);
  late final TextEditingController _codeCtrl = TextEditingController(text: widget.store.code);
  late final TextEditingController _deptCtrl = TextEditingController(text: widget.store.department);
  late final TextEditingController _mgrCtrl = TextEditingController(text: widget.store.managerName ?? '');
  late bool _isActive = widget.store.isActive;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _deptCtrl.dispose();
    _mgrCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Store name is required.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      await HotelInventoryService.updateStore(widget.store.id, {
        'name': _nameCtrl.text.trim(),
        'code': _codeCtrl.text.trim(),
        'department': _deptCtrl.text.trim(),
        'manager_name': _mgrCtrl.text.trim().isEmpty ? null : _mgrCtrl.text.trim(),
        'is_active': _isActive,
      });
      if (!mounted) return;
      Navigator.pop(context);
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _saving = false; _error = HotelInventoryService.extractError(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final accent = s.isActive ? const Color(0xFF16A34A) : const Color(0xFF64748B);

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            DetailPanelHeader(
              title: s.name,
              subtitle: '${s.code} • ${s.isActive ? 'Active' : 'Inactive'}',
              icon: Icons.store_rounded,
              accent: accent,
              trailingActions: [
                IconButton(
                  tooltip: _editing ? 'View Mode' : 'Edit Store',
                  onPressed: () => setState(() => _editing = !_editing),
                  icon: Icon(_editing ? Icons.visibility_outlined : Icons.edit_outlined, color: const Color(0xFF1D4ED8)),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_error != null) ...[
                      Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                      const SizedBox(height: 10),
                    ],
                    if (!_editing) ...[
                      _kv('Store Code', s.code, textPrimary, textSecondary),
                      _kv('Store Name', s.name, textPrimary, textSecondary),
                      _kv('Department', s.department, textPrimary, textSecondary),
                      _kv('Manager', s.managerName ?? '-', textPrimary, textSecondary),
                      _kv('Status', s.isActive ? 'Active' : 'Inactive', textPrimary, textSecondary),
                    ] else ...[
                      TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Store Name *', border: OutlineInputBorder(), isDense: true)),
                      const SizedBox(height: 10),
                      TextField(controller: _codeCtrl, decoration: const InputDecoration(labelText: 'Code', border: OutlineInputBorder(), isDense: true)),
                      const SizedBox(height: 10),
                      TextField(controller: _deptCtrl, decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder(), isDense: true)),
                      const SizedBox(height: 10),
                      TextField(controller: _mgrCtrl, decoration: const InputDecoration(labelText: 'Manager Name', border: OutlineInputBorder(), isDense: true)),
                      const SizedBox(height: 10),
                      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Active Store'), value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            await HotelInventoryService.deleteStore(s.id);
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            widget.onMutated();
                          },
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                    icon: const Icon(Icons.delete_outline_rounded, size: 17),
                    label: const Text('Delete'),
                  ),
                  const Spacer(),
                  if (_editing)
                    ElevatedButton.icon(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.save_rounded, size: 16),
                      label: Text(_saving ? 'Saving...' : 'Save Changes'),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: () => setState(() => _editing = true),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Store'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryUnitDetailPanel extends StatefulWidget {
  final InventoryUnit unit;
  final String propertyId;
  final VoidCallback onMutated;

  const _InventoryUnitDetailPanel({required this.unit, required this.propertyId, required this.onMutated});

  @override
  State<_InventoryUnitDetailPanel> createState() => _InventoryUnitDetailPanelState();
}

class _InventoryUnitDetailPanelState extends State<_InventoryUnitDetailPanel> {
  bool _editing = false;
  bool _saving = false;
  String? _error;
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.unit.name);
  late final TextEditingController _codeCtrl = TextEditingController(text: widget.unit.shortCode);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _codeCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Unit name and short code are required.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      await HotelInventoryService.deleteUnit(widget.unit.id);
      await HotelInventoryService.createUnit({
        'property_id': widget.propertyId,
        'name': _nameCtrl.text.trim(),
        'short_code': _codeCtrl.text.trim(),
      });
      if (!mounted) return;
      Navigator.pop(context);
      widget.onMutated();
    } catch (e) {
      if (!mounted) return;
      setState(() { _saving = false; _error = HotelInventoryService.extractError(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            DetailPanelHeader(
              title: u.name,
              subtitle: 'Short Code: ${u.shortCode}',
              icon: Icons.straighten_rounded,
              accent: const Color(0xFF1D4ED8),
              trailingActions: [
                IconButton(
                  tooltip: _editing ? 'View Mode' : 'Edit Unit',
                  onPressed: () => setState(() => _editing = !_editing),
                  icon: Icon(_editing ? Icons.visibility_outlined : Icons.edit_outlined, color: const Color(0xFF1D4ED8)),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_error != null) ...[
                      Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
                      const SizedBox(height: 10),
                    ],
                    if (!_editing) ...[
                      _kv('Unit Name', u.name, textPrimary, textSecondary),
                      _kv('Short Code', u.shortCode, textPrimary, textSecondary),
                    ] else ...[
                      TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Unit Name *', border: OutlineInputBorder(), isDense: true)),
                      const SizedBox(height: 10),
                      TextField(controller: _codeCtrl, decoration: const InputDecoration(labelText: 'Short Code *', border: OutlineInputBorder(), isDense: true)),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            await HotelInventoryService.deleteUnit(u.id);
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            widget.onMutated();
                          },
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                    icon: const Icon(Icons.delete_outline_rounded, size: 17),
                    label: const Text('Delete'),
                  ),
                  const Spacer(),
                  if (_editing)
                    ElevatedButton.icon(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.save_rounded, size: 16),
                      label: Text(_saving ? 'Saving...' : 'Save Changes'),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: () => setState(() => _editing = true),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Unit'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _kv(String k, String v, Color textPrimary, Color textSecondary) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(k, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
          Expanded(child: Text(v, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary))),
        ],
      ),
    );
