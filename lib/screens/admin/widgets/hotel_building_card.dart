import 'package:material_ui/material_ui.dart';
import '../../../config/api_constants.dart';
import '../models/hotel_building_model.dart';

class HotelBuildingCard extends StatelessWidget {
  final HotelBuilding building;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;
  final VoidCallback onEditLicenses;
  final VoidCallback onManageDepartmentUsers;
  final VoidCallback onDelete;

  const HotelBuildingCard({
    super.key,
    required this.building,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
    required this.onViewDetails,
    required this.onEdit,
    required this.onEditLicenses,
    required this.onManageDepartmentUsers,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final b = building;
    return InkWell(
      onTap: onViewDetails,
      borderRadius: BorderRadius.circular(16),
      child: Container(
      padding: const EdgeInsets.all(18),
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
              Builder(builder: (_) {
                final rawUrl = b.profileImageUrl;
                final hasImg = rawUrl != null && rawUrl.isNotEmpty;
                final fullUrl = hasImg
                    ? (rawUrl.startsWith('http')
                        ? rawUrl
                        : '${ApiConstants.baseUrl}${rawUrl.startsWith('/') ? '' : '/'}$rawUrl')
                    : null;
                return Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.25 : 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: fullUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            fullUrl,
                            width: 38,
                            height: 38,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.domain_rounded,
                              size: 19,
                              color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                            ),
                          ),
                        )
                      : Icon(
                          Icons.domain_rounded,
                          size: 19,
                          color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                        ),
                );
              }),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary),
                    ),
                    Text(
                      'Code: ${b.code} • ${b.totalFloors} Floor(s)',
                      style: TextStyle(fontSize: 11.5, color: textSecondary),
                    ),
                  ],
                ),
              ),
              _statusBadge(
                b.isActive ? 'Active' : 'Inactive',
                b.isActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (b.address.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 14, color: textSecondary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    b.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          if (b.description.isNotEmpty) ...[
            Text(
              b.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, height: 1.35, color: textPrimary.withValues(alpha: 0.85)),
            ),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (b.isMain) _statusBadge('Main', const Color(0xFF1E3A8A)),
              if (b.logins.isNotEmpty) _statusBadge('${b.logins.length} Logins', const Color(0xFF10B981)),
              if (b.gstNo.isNotEmpty) _statusBadge('GST: ${b.gstNo}', const Color(0xFF7C3AED)),
              if (b.gstCertificateFile != null && b.gstCertificateFile!.isNotEmpty)
                _statusBadge('GST Cert ✓', const Color(0xFF16A34A)),
              if (b.tradeLicenceFile != null && b.tradeLicenceFile!.isNotEmpty)
                _statusBadge('Trade Licence ✓', const Color(0xFF16A34A)),
              if (b.fireLicenceFile != null && b.fireLicenceFile!.isNotEmpty)
                _statusBadge('Fire Licence ✓', const Color(0xFF16A34A)),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 10),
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
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1E3A8A),
                    side: BorderSide(color: const Color(0xFF1E3A8A).withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onManageDepartmentUsers,
                  icon: const Icon(Icons.manage_accounts_outlined, size: 15),
                  label: const Text('Dept Users', overflow: TextOverflow.ellipsis),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textPrimary,
                    side: BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onEditLicenses,
                  icon: const Icon(Icons.verified_user_outlined, size: 15),
                  label: const Text('Licenses'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Delete Building',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFDC2626)),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
