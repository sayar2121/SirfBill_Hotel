import 'package:flutter/material.dart';
import '../models/room_category_model.dart';
import '../services/room_category_service.dart';

class RoomCategoryCard extends StatelessWidget {
  final RoomCategoryItem category;
  final String scopeLabel;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;
  final VoidCallback onViewDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const RoomCategoryCard({
    super.key,
    required this.category,
    required this.scopeLabel,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
    required this.onViewDetails,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final thumbUrl = category.photos.isNotEmpty
        ? RoomCategoryItem.fullPhotoUrl(category.photos.first)
        : '';

    return InkWell(
      onTap: onViewDetails,
      borderRadius: BorderRadius.circular(16),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: thumbUrl.isNotEmpty
                    ? Image.network(
                        thumbUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _photoPlaceholder(isDark),
                      )
                    : _photoPlaceholder(isDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${category.basePrice.toStringAsFixed(2)} / night',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
                    ),
                  ],
                ),
              ),
              _badge(scopeLabel, category.buildingId == null ? const Color(0xFF1E3A8A) : const Color(0xFF7C3AED)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _badge('Adults: ${category.maxAdults}', const Color(0xFF0284C7)),
              _badge('Children: ${category.maxChildren}', const Color(0xFF0284C7)),
              _badge('Std: ${category.standardOccupancy}', const Color(0xFF16A34A)),
              _badge('Extra Bed: ₹${category.extraBedCharge.toStringAsFixed(0)}', const Color(0xFFD97706)),
            ],
          ),
          if (category.amenities.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ...category.amenities.take(5).map((a) => _chip(a, isDark, borderColor, textPrimary)),
                if (category.amenities.length > 5) _badge('+${category.amenities.length - 5} more', textSecondary),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onViewDetails,
                  icon: const Icon(Icons.visibility_outlined, size: 15),
                  label: const Text('Details'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textPrimary,
                    side: BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'Edit Room Category',
                child: IconButton(
                  onPressed: onEdit,
                  icon: Icon(Icons.edit_outlined, size: 18, color: textPrimary),
                ),
              ),
              Tooltip(
                message: 'Delete Room Category',
                child: IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  Widget _photoPlaceholder(bool isDark) {
    return Container(
      width: 56,
      height: 56,
      color: const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.25 : 0.1),
      child: Icon(Icons.bed_rounded, color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A)),
    );
  }

  Widget _chip(String label, bool isDark, Color borderColor, Color textPrimary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary)),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class RoomCategoryDetailsDialog extends StatefulWidget {
  final RoomCategoryItem initial;
  final String scopeLabel;
  final String propertyName;

  const RoomCategoryDetailsDialog({
    super.key,
    required this.initial,
    required this.scopeLabel,
    this.propertyName = '',
  });

  @override
  State<RoomCategoryDetailsDialog> createState() => _RoomCategoryDetailsDialogState();
}

class _RoomCategoryDetailsDialogState extends State<RoomCategoryDetailsDialog> {
  late RoomCategoryItem _item;
  bool _refreshing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _item = widget.initial;
  }

  Future<void> _refresh() async {
    setState(() {
      _refreshing = true;
      _error = null;
    });
    try {
      final latest = await RoomCategoryService.fetchRoomCategoryById(_item.id);
      if (!mounted) return;
      setState(() {
        _item = latest;
        _refreshing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _refreshing = false;
        _error = RoomCategoryService.extractErrorMessage(e);
      });
    }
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borderColor)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  const Icon(Icons.category_rounded, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_item.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary))),
                  IconButton(tooltip: 'Refresh', onPressed: _refreshing ? null : _refresh, icon: Icon(Icons.refresh_rounded, color: textSecondary)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: textSecondary)),
                ],
              ),
            ),
            Divider(height: 1, color: borderColor),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_refreshing) const Padding(padding: EdgeInsets.only(bottom: 10), child: LinearProgressIndicator(minHeight: 2)),
                    if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12))),
                    if (_item.photos.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _item.photos.map((p) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              RoomCategoryItem.fullPhotoUrl(p),
                              width: 110,
                              height: 82,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(width: 110, height: 82, color: borderColor, child: const Icon(Icons.broken_image_outlined)),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _row('Scope', widget.scopeLabel, textPrimary, textSecondary),
                    if (widget.propertyName.isNotEmpty) _row('Property', widget.propertyName, textPrimary, textSecondary),
                    _row('Base Price', '₹${_item.basePrice.toStringAsFixed(2)} / night', textPrimary, textSecondary),
                    _row('Max Adults', '${_item.maxAdults}', textPrimary, textSecondary),
                    _row('Max Children', '${_item.maxChildren}', textPrimary, textSecondary),
                    _row('Standard Occupancy', '${_item.standardOccupancy}', textPrimary, textSecondary),
                    _row('Extra Bed Charge', '₹${_item.extraBedCharge.toStringAsFixed(2)}', textPrimary, textSecondary),
                    _row('Category ID', _item.id, textPrimary, textSecondary),
                    if (_item.createdAt != null) _row('Created At', _item.createdAt!, textPrimary, textSecondary),
                    if (_item.updatedAt != null) _row('Updated At', _item.updatedAt!, textPrimary, textSecondary),
                    const SizedBox(height: 10),
                    Text('Amenities', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textSecondary)),
                    const SizedBox(height: 6),
                    if (_item.amenities.isEmpty)
                      Text('No amenities listed.', style: TextStyle(fontSize: 12, color: textSecondary))
                    else
                      Wrap(spacing: 6, runSpacing: 6, children: _item.amenities.map((a) => Chip(label: Text(a, style: const TextStyle(fontSize: 11.5)))).toList()),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary))),
          Expanded(child: SelectableText(value, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary))),
        ],
      ),
    );
  }
}
