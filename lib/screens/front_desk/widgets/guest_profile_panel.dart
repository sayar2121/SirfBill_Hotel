import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/api_constants.dart';
import '../../../providers/hotel_property_context_provider.dart';
import '../models/guest_crm_models.dart';
import '../models/pms_reservation_models.dart';
import '../services/guest_crm_service.dart';
import 'damage_notice_email_dialog.dart';
import 'guest_damage_logs_tab.dart';
import 'guest_identity_documents_section.dart';
import 'reservation_detail_panel.dart';

class GuestProfilePanel extends StatefulWidget {
  final GuestCrmProfile guest;
  final bool loadingDetail;
  final String activeTab;
  final ValueChanged<String> onTabChanged;
  final VoidCallback onEditProfile;
  final VoidCallback onDeleteGuest;
  final ValueChanged<GuestCrmProfile> onGuestUpdated;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  const GuestProfilePanel({
    super.key,
    required this.guest,
    this.loadingDetail = false,
    required this.activeTab,
    required this.onTabChanged,
    required this.onEditProfile,
    required this.onDeleteGuest,
    required this.onGuestUpdated,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  @override
  State<GuestProfilePanel> createState() => _GuestProfilePanelState();
}

class _GuestProfilePanelState extends State<GuestProfilePanel> {
  final List<PendingGuestDoc> _extraDocs = [];
  bool _showUploadDocs = false;
  bool _uploading = false;

  Color _catColor(String cat) {
    return switch (cat) {
      'VIP' => const Color(0xFF2563EB),
      'Corporate' => const Color(0xFF1D4ED8),
      'Loyal' => const Color(0xFF7C3AED),
      _ => const Color(0xFF16A34A),
    };
  }

  Future<void> _openDoc(String? url) async {
    if (url == null || url.isEmpty) return;
    final full = url.startsWith('http') ? url : '${ApiConstants.baseUrl}$url';
    final uri = Uri.tryParse(full);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _uploadBatch() async {
    final ready = _extraDocs.where((d) => d.bytes != null).toList();
    if (ready.isEmpty) return;
    setState(() => _uploading = true);
    try {
      final updated = await GuestCrmService.uploadDocumentsBatch(
        guestId: widget.guest.id,
        documents: ready
            .map((d) => (
                  bytes: d.bytes!,
                  fileName: d.fileName,
                  idType: d.idType,
                  idNumber: d.idNumber,
                  customDetails: d.customDetails,
                ))
            .toList(),
      );
      if (!mounted) return;
      setState(() {
        _extraDocs.clear();
        _showUploadDocs = false;
        _uploading = false;
      });
      widget.onGuestUpdated(updated);
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(GuestCrmService.extractErrorMessage(e))),
      );
    }
  }

  Future<void> _deleteDoc(int idx) async {
    try {
      final updated = await GuestCrmService.deleteDocument(widget.guest.id, idx);
      if (!mounted) return;
      widget.onGuestUpdated(updated);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFDC2626), content: Text(GuestCrmService.extractErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.guest;
    final catColor = _catColor(g.category);
    final initials = g.fullName
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final textPrimary = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = widget.isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.loadingDetail) const Padding(padding: EdgeInsets.only(bottom: 10), child: LinearProgressIndicator(minHeight: 2)),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: catColor.withValues(alpha: 0.14),
                    child: Text(initials.isEmpty ? 'G' : initials, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: catColor)),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('${g.email.isNotEmpty ? '${g.email} • ' : ''}${g.phone}', style: TextStyle(fontSize: 12, color: textSecondary)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          _pill(g.category, catColor),
                          if (g.guestCode.isNotEmpty) _pill(g.guestCode, const Color(0xFF0F766E)),
                          _pill('${g.loyaltyPoints} pts', const Color(0xFF7C3AED)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: 14,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _statBox('Total Stays', '${g.totalStays}'),
                  _statBox('Total Spent', '₹${g.totalSpent.toStringAsFixed(0)}'),
                  _statBox('Last Stay', g.lastStayDate.isEmpty ? '—' : g.lastStayDate),
                  if (g.pendingDamageDues > 0)
                    _pill('Damage Dues: ₹${g.pendingDamageDues.toStringAsFixed(0)}', const Color(0xFFDC2626)),
                  ElevatedButton.icon(
                    onPressed: widget.onEditProfile,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Edit Profile', style: TextStyle(fontSize: 12.5)),
                  ),
                  if (g.reservations.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: () async {
                        final propId = ProviderScope.containerOf(context, listen: false).read(hotelPropertyContextProvider).propertyId;
                        final latest = g.reservations.first;
                        final sent = await showDamageNoticeEmailDialog(
                          context,
                          propertyId: propId,
                          reservationId: latest.id,
                          guestName: g.fullName,
                          guestEmail: g.email,
                          bookingCode: latest.bookingCode,
                          stayDates: '${latest.checkInDate} to ${latest.checkOutDate}',
                        );
                        if (sent && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Email sent to ${g.email.isNotEmpty ? g.email : g.fullName}.')),
                          );
                        }
                      },
                      icon: const Icon(Icons.email_outlined, size: 15),
                      label: const Text('Send Email', style: TextStyle(fontSize: 12.5)),
                    ),
                  OutlinedButton.icon(
                    onPressed: widget.onDeleteGuest,
                    style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                    icon: const Icon(Icons.delete_outline_rounded, size: 15),
                    label: const Text('Delete', style: TextStyle(fontSize: 12.5)),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 26),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: ['Overview', 'Bookings', 'Damage & HK Logs', 'Personal Info', 'Documents', 'Loyalty', 'Notes'].map((tab) {
              final active = tab == widget.activeTab;
              return ChoiceChip(
                label: Text(tab, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: active ? Colors.white : textPrimary)),
                selected: active,
                selectedColor: const Color(0xFF0F172A),
                onSelected: (_) => widget.onTabChanged(tab),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _buildTabBody(g, textPrimary, textSecondary),
        ],
      ),
    );
  }

  Widget _buildTabBody(GuestCrmProfile g, Color textPrimary, Color textSecondary) {
    if (widget.activeTab == 'Bookings') {
      if (g.reservations.isEmpty) return Text('No reservation history found for this guest.', style: TextStyle(color: textSecondary));
      return Column(
        children: g.reservations.map((r) {
          final c = reservationStatusColor(r.status);
          return InkWell(
            onTap: () => showReservationDetailPanel(context: context, reservationId: r.id, onMutated: () {}),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: widget.borderColor)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${r.bookingCode} • ${r.source}', style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary)),
                        Text('${r.checkInDate} → ${r.checkOutDate} (${r.nights}N) • ${r.paymentStatus}', style: TextStyle(fontSize: 12, color: textSecondary)),
                      ],
                    ),
                  ),
                  Text('₹${r.totalEstimatedCharges.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w800, color: textPrimary)),
                  const SizedBox(width: 10),
                  _pill(r.status, c),
                ],
              ),
            ),
          );
        }).toList(),
      );
    }
    if (widget.activeTab == 'Damage & HK Logs') {
      return GuestDamageLogsTab(
        guest: g,
        borderColor: widget.borderColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        onGuestUpdated: widget.onGuestUpdated,
      );
    }
    if (widget.activeTab == 'Personal Info') {
      return Column(
        children: [
          _kv('Full Name', g.fullName),
          _kv('Phone', g.phone),
          _kv('Email', g.email),
          _kv('Address', g.address),
          _kv('Country', g.country),
          _kv('Date of Birth', g.dob),
          _kv('Gender', g.gender),
        ],
      );
    }
    if (widget.activeTab == 'Documents') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Saved Identity Documents (${g.idDocuments.length})', style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary))),
              TextButton.icon(
                onPressed: () => setState(() => _showUploadDocs = !_showUploadDocs),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: Text(_showUploadDocs ? 'Hide Upload' : '+ Add Documents'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (g.idDocuments.isEmpty)
            Text('No ID documents uploaded yet.', style: TextStyle(color: textSecondary))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(g.idDocuments.length, (i) {
                final d = g.idDocuments[i];
                final details = d.customDetails.isNotEmpty ? ' • ${d.customDetails}' : '';
                return InputChip(
                  avatar: Icon(d.documentUrl != null ? Icons.open_in_new_rounded : Icons.badge_outlined, size: 15),
                  label: Text('${d.idType} ${d.maskedNumber}$details', style: const TextStyle(fontSize: 12)),
                  onPressed: d.documentUrl != null ? () => _openDoc(d.documentUrl) : null,
                  onDeleted: () => _deleteDoc(i),
                );
              }),
            ),
          if (_showUploadDocs) ...[
            const SizedBox(height: 12),
            GuestIdentityDocumentsSection(
              title: 'Upload Additional Documents',
              rows: _extraDocs,
              onChanged: () => setState(() {}),
              border: widget.borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              uploading: _uploading,
              onUploadBatch: _uploadBatch,
            ),
          ],
        ],
      );
    }
    if (widget.activeTab == 'Loyalty') {
      return Column(
        children: [
          _kv('Membership Tier', g.category),
          _kv('Loyalty Points', '${g.loyaltyPoints} pts'),
          _kv('Total Stays', '${g.totalStays}'),
          _kv('Total Spent', '₹${g.totalSpent.toStringAsFixed(2)}'),
          _kv('Outstanding Balance', '₹${g.outstandingBalance.toStringAsFixed(2)}'),
          _kv('Last Stay', g.lastStayDate),
        ],
      );
    }
    if (widget.activeTab == 'Notes') {
      return Text(g.notes.isNotEmpty ? g.notes : 'No notes recorded.', style: TextStyle(fontSize: 13.5, color: textPrimary));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _kv('Guest Code', g.guestCode),
        _kv('Category', g.category),
        _kv('Country', g.country),
        _kv('Address', g.address),
        _kv('Documents', '${g.idDocuments.length} saved'),
        _kv('Notes', g.notes),
      ],
    );
  }

  Widget _pill(String txt, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Text(txt, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
      );

  Widget _statBox(String label, String val) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      );

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            SizedBox(width: 150, child: Text(k, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)))),
            Expanded(child: Text(v.isEmpty ? '—' : v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          ],
        ),
      );
}
