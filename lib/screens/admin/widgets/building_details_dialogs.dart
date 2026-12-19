import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/api_constants.dart';
import '../models/hotel_building_model.dart';

class BuildingDetailsDialog extends StatelessWidget {
  final HotelBuilding building;
  final String propertyName;
  final List<BuildingRoleLogin> logins;
  final VoidCallback onEdit;
  final VoidCallback onEditLicenses;
  final VoidCallback onManageDepartmentUsers;
  final VoidCallback onDelete;

  const BuildingDetailsDialog({
    super.key,
    required this.building,
    this.propertyName = '',
    required this.logins,
    required this.onEdit,
    required this.onEditLicenses,
    required this.onManageDepartmentUsers,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final effectiveLogins = logins.isNotEmpty ? logins : building.logins;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  Builder(builder: (_) {
                    final rawUrl = building.profileImageUrl;
                    final hasImg = rawUrl != null && rawUrl.isNotEmpty;
                    final fullUrl = hasImg
                        ? (rawUrl.startsWith('http')
                            ? rawUrl
                            : '${ApiConstants.baseUrl}${rawUrl.startsWith('/') ? '' : '/'}$rawUrl')
                        : null;
                    return Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.25 : 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: fullUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                fullUrl,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.domain_rounded,
                                  color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                                  size: 22,
                                ),
                              ),
                            )
                          : Icon(
                              Icons.domain_rounded,
                              color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                              size: 22,
                            ),
                    );
                  }),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          building.name,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textPrimary),
                        ),
                        Text(
                          'Code: ${building.code} • ${building.totalFloors} Floor(s)',
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: textSecondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: borderColor),
            Flexible(
              child: Scrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  primary: true,
                  padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _badge(
                          building.isActive ? 'Active' : 'Inactive',
                          building.isActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                        ),
                        if (building.isMain) _badge('Main Building', const Color(0xFF1E3A8A)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _detailRow('Building ID', building.id, textPrimary, textSecondary),
                    _detailRow('Short Code', building.code.isEmpty ? '—' : building.code, textPrimary, textSecondary),
                    if (propertyName.trim().isNotEmpty)
                      _detailRow('Property', propertyName.trim(), textPrimary, textSecondary),
                    if (building.tenantId != null && building.tenantId!.isNotEmpty)
                      _detailRow('Tenant ID', building.tenantId!, textPrimary, textSecondary),
                    _detailRow('Address', building.address.isEmpty ? '—' : building.address, textPrimary, textSecondary),
                    _detailRow('Description', building.description.isEmpty ? '—' : building.description, textPrimary, textSecondary),
                    _detailRow('Trade Licence No', building.tradeLicenceNo.isEmpty ? '—' : building.tradeLicenceNo, textPrimary, textSecondary),
                    if (building.tradeLicenceFile != null && building.tradeLicenceFile!.isNotEmpty)
                      _fileRow(context, 'Trade Licence File', building.tradeLicenceFile!, textPrimary, textSecondary),
                    _detailRow('GST No', building.gstNo.isEmpty ? '—' : building.gstNo, textPrimary, textSecondary),
                    if (building.gstCertificateFile != null && building.gstCertificateFile!.isNotEmpty)
                      _fileRow(context, 'GST Cert File', building.gstCertificateFile!, textPrimary, textSecondary),
                    _detailRow('Fire Licence No', building.fireLicenceNo.isEmpty ? '—' : building.fireLicenceNo, textPrimary, textSecondary),
                    if (building.fireLicenceFile != null && building.fireLicenceFile!.isNotEmpty)
                      _fileRow(context, 'Fire Licence File', building.fireLicenceFile!, textPrimary, textSecondary),
                    if (building.createdAt != null && building.createdAt!.isNotEmpty)
                      _detailRow('Created At', building.createdAt!, textPrimary, textSecondary),
                    const SizedBox(height: 10),
                    Text('Amenities', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textSecondary)),
                    const SizedBox(height: 6),
                    if (building.amenities.isEmpty)
                      Text('No amenities listed', style: TextStyle(fontSize: 12.5, color: textSecondary))
                    else
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: building.amenities
                            .map((a) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Text(a, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: textPrimary)),
                                ))
                            .toList(),
                      ),
                    if (building.photos.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text('Building Photos', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textSecondary)),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: building.photos.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (ctx, i) {
                            final p = building.photos[i];
                            final pUrl = p.startsWith('http')
                                ? p
                                : '${ApiConstants.baseUrl}${p.startsWith('/') ? '' : '/'}$p';
                            return InkWell(
                              onTap: () => showDialog<void>(
                                context: context,
                                builder: (dCtx) => Dialog(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 720, maxHeight: 640),
                                    child: InteractiveViewer(
                                      child: Image.network(pUrl, fit: BoxFit.contain),
                                    ),
                                  ),
                                ),
                              ),
                              borderRadius: BorderRadius.circular(10),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  pUrl,
                                  width: 110,
                                  height: 82,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 110,
                                    height: 82,
                                    color: borderColor,
                                    child: const Icon(Icons.broken_image_outlined),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text('Department Role Logins', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                    const SizedBox(height: 8),
                    if (effectiveLogins.isEmpty)
                      Text('No logins found — click Dept Users below to view/manage.', style: TextStyle(fontSize: 12.5, color: textSecondary))
                    else
                      ...effectiveLogins.map((l) => BuildingLoginTile(login: l)),
                  ],
                ),
              ),
              ),
            ),
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onDelete();
                      },
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Delete'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onManageDepartmentUsers();
                      },
                      icon: const Icon(Icons.manage_accounts_outlined, size: 16),
                      label: const Text('Dept Users'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onEdit();
                      },
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onEditLicenses();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F766E),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.verified_user_outlined, size: 16),
                      label: const Text('Licenses'),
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

  Widget _fileRow(BuildContext context, String label, String filePath, Color textPrimary, Color textSecondary) {
    final fullUrl = filePath.startsWith('http')
        ? filePath
        : '${ApiConstants.baseUrl}${filePath.startsWith('/') ? '' : '/'}$filePath';
    final fileName = filePath.split('/').last;
    final lower = fileName.toLowerCase();
    final isImage = lower.endsWith('.png') || lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.webp');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary)),
          ),
          Expanded(
            child: InkWell(
              onTap: () async {
                if (!isImage) {
                  final uri = Uri.tryParse(fullUrl);
                  if (uri != null) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                  return;
                }
                showDialog<void>(
                  context: context,
                  builder: (ctx) => Dialog(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720, maxHeight: 640),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                                ),
                                IconButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  icon: const Icon(Icons.close),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: isImage
                                  ? InteractiveViewer(
                                      child: Image.network(
                                        fullUrl,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => Center(
                                          child: Text('Could not load image:\n$fullUrl', textAlign: TextAlign.center),
                                        ),
                                      ),
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.insert_drive_file_outlined, size: 48),
                                        const SizedBox(height: 8),
                                        SelectableText(fileName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 6),
                                        SelectableText(fullUrl, style: const TextStyle(fontSize: 12)),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D9488).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF0D9488).withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isImage) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          fullUrl,
                          width: 24,
                          height: 24,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, size: 18, color: Color(0xFF0D9488)),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ] else ...[
                      const Icon(Icons.description_outlined, size: 18, color: Color(0xFF0D9488)),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        'View $label',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0D9488)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.open_in_new_rounded, size: 14, color: Color(0xFF0D9488)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary)),
          ),
          Expanded(
            child: SelectableText(value, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) {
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

class BuildingLoginsDialog extends StatelessWidget {
  final HotelBuilding building;
  final List<BuildingRoleLogin> logins;

  const BuildingLoginsDialog({
    super.key,
    required this.building,
    required this.logins,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.vpn_key_rounded, color: Color(0xFF10B981)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Building Logins Created — ${building.name}',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.35)),
                ),
                child: const Text(
                  'Copy and save these passwords now — they are only returned once upon creation and cannot be fetched again later.',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFD97706)),
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: logins.map((l) => BuildingLoginTile(login: l)).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BuildingLoginTile extends StatelessWidget {
  final BuildingRoleLogin login;

  const BuildingLoginTile({super.key, required this.login});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final passDisplay = login.password != null && login.password!.isNotEmpty
        ? 'Pass: ${login.password}'
        : 'Pass: —';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  login.role.replaceAll('_', ' ').toUpperCase(),
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF10B981)),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  'ID: ${login.loginId}   •   $passDisplay',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimary),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy credentials',
            icon: Icon(Icons.copy_rounded, size: 17, color: textSecondary),
            onPressed: () {
              final text = login.password != null && login.password!.isNotEmpty
                  ? 'Role: ${login.role}\nLogin ID: ${login.loginId}\nPassword: ${login.password}'
                  : 'Role: ${login.role}\nLogin ID: ${login.loginId}';
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Copied ${login.role} credentials')),
              );
            },
          ),
        ],
      ),
    );
  }
}
