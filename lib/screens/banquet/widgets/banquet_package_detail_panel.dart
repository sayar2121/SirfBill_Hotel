import 'package:material_ui/material_ui.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../models/banquet_models.dart';
import '../services/banquet_service.dart';
import 'banquet_package_dialog.dart';

Future<void> showBanquetPackageDetailPanel({
  required BuildContext context,
  required BanquetPackage package,
  required String propertyId,
  required bool canEdit,
  required VoidCallback onMutated,
  VoidCallback? onUseInQuotation,
}) {
  return showResponsiveDetailPanel<void>(
    context: context,
    barrierLabel: 'Package Details',
    desktopWidth: 420,
    dialogMaxWidth: 500,
    child: _BanquetPackageDetailPanel(
      package: package,
      propertyId: propertyId,
      canEdit: canEdit,
      onMutated: onMutated,
      onUseInQuotation: onUseInQuotation,
    ),
  );
}

class _BanquetPackageDetailPanel extends StatelessWidget {
  final BanquetPackage package;
  final String propertyId;
  final bool canEdit;
  final VoidCallback onMutated;
  final VoidCallback? onUseInQuotation;

  const _BanquetPackageDetailPanel({
    required this.package,
    required this.propertyId,
    required this.canEdit,
    required this.onMutated,
    this.onUseInQuotation,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accent = Color(0xFF16A34A);

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 10, 16),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.2 : 0.08),
                border: Border(bottom: BorderSide(color: border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(package.name, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: textPrimary)),
                        Text('${package.category} • ${package.isActive ? 'Active' : 'Inactive'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: accent)),
                      ],
                    ),
                  ),
                  if (canEdit)
                    IconButton(
                      tooltip: 'Edit Package',
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => BanquetPackageDialog(
                          propertyId: propertyId,
                          existing: package,
                          onSaved: () {
                            Navigator.pop(context);
                            onMutated();
                          },
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, color: Color(0xFF1D4ED8)),
                    ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row('Category', package.category, textPrimary, textSecondary),
                    _row('Price', '₹${package.price.toStringAsFixed(0)} / ${package.unit}', textPrimary, textSecondary),
                    _row('Event Type', (package.eventType ?? '').isNotEmpty ? package.eventType! : 'All Event Types', textPrimary, textSecondary),
                    _row('Status', package.isActive ? 'Active' : 'Inactive', textPrimary, textSecondary),
                    if (package.description.isNotEmpty) _row('Description', package.description, textPrimary, textSecondary),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
              child: Row(
                children: [
                  if (canEdit) ...[
                    TextButton.icon(
                      onPressed: () async {
                        try {
                          await BanquetService.deletePackage(package.id);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          onMutated();
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(BanquetService.extractErrorMessage(e))),
                          );
                        }
                      },
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: const Text('Delete'),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => BanquetPackageDialog(
                          propertyId: propertyId,
                          existing: package,
                          onSaved: () {
                            Navigator.pop(context);
                            onMutated();
                          },
                        ),
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Package'),
                    ),
                  ] else if (onUseInQuotation != null) ...[
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onUseInQuotation!();
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Use in New Quotation'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v, Color textPrimary, Color textSecondary) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 105, child: Text(k, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
            Expanded(child: Text(v, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary))),
          ],
        ),
      );
}
