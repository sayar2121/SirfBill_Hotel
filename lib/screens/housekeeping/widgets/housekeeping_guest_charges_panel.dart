import 'package:material_ui/material_ui.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/responsive_detail_panel.dart';
import '../../front_desk/models/pms_reservation_models.dart';
import '../../front_desk/services/pms_reservation_service.dart';

class HousekeepingGuestChargesPanel extends StatefulWidget {
  final PmsReservationSummary reservation;
  final Future<bool> Function() onAddDamage;
  final Future<void> Function(PmsReservationFullDetails details, {String? defaultDesc, double? defaultAmount}) onSendWarningEmail;

  const HousekeepingGuestChargesPanel({
    super.key,
    required this.reservation,
    required this.onAddDamage,
    required this.onSendWarningEmail,
  });

  @override
  State<HousekeepingGuestChargesPanel> createState() => _HousekeepingGuestChargesPanelState();
}

class _HousekeepingGuestChargesPanelState extends State<HousekeepingGuestChargesPanel> {
  PmsReservationFullDetails? _details;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await PmsReservationService.fetchDetails(widget.reservation.id);
      if (mounted) setState(() { _details = d; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _details;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final damageNotes = d?.housekeepingNotes.where((n) => (n['type'] ?? '').toString().toLowerCase() == 'damage').toList() ?? const [];
    final defaultAmt = damageNotes.fold<double>(0, (s, n) => s + (double.tryParse((n['amount'] ?? 0).toString()) ?? 0));
    final defaultDesc = damageNotes.map((n) => (n['note'] ?? '').toString()).where((s) => s.isNotEmpty).join('; ');

    return Material(
      color: bg,
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            DetailPanelHeader(
              title: 'Room ${widget.reservation.roomNumber ?? '-'} • ${widget.reservation.guestName}',
              subtitle: '${widget.reservation.bookingCode} • ${widget.reservation.status}',
              icon: Icons.person_outline_rounded,
              accent: widget.reservation.status == 'CheckedIn' ? const Color(0xFF16A34A) : const Color(0xFF64748B),
            ),
            Expanded(
              child: _loading
                  ? const Padding(padding: EdgeInsets.all(20), child: AppDetailPanelSkeleton())
                  : d == null
                      ? const Center(child: Text('Could not load reservation details.'))
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Guest Information', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                              const SizedBox(height: 8),
                              _kv('Guest Name', d.summary.guestName, textPrimary, textSecondary),
                              _kv('Phone', (d.guest?['phone'] ?? '—').toString(), textPrimary, textSecondary),
                              _kv('Email', (d.guest?['email'] ?? '—').toString(), textPrimary, textSecondary),
                              _kv('Stay Dates', '${d.summary.checkInDate} → ${d.summary.checkOutDate} (${d.summary.nights}N)', textPrimary, textSecondary),
                              const Divider(height: 22),
                              Text('Applied Charges (${d.folioItems.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                              const SizedBox(height: 6),
                              if (d.folioItems.isEmpty)
                                Text('No itemized charges.', style: TextStyle(fontSize: 12, color: textSecondary))
                              else
                                ...d.folioItems.map((c) => Padding(
                                      padding: const EdgeInsets.only(bottom: 5),
                                      child: Row(children: [
                                        Expanded(child: Text((c['description'] ?? c['item_type'] ?? 'Charge').toString(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary))),
                                        Text('₹${(double.tryParse((c['amount'] ?? 0).toString()) ?? 0).toStringAsFixed(2)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textPrimary)),
                                      ]),
                                    )),
                              if (d.housekeepingNotes.isNotEmpty) ...[
                                const Divider(height: 22),
                                Text('Housekeeping & Damage Notes (${d.housekeepingNotes.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
                                const SizedBox(height: 6),
                                ...d.housekeepingNotes.map((n) => Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Text('• [${n['type'] ?? 'Note'}] ${n['note'] ?? ''} ${(double.tryParse((n['amount'] ?? 0).toString()) ?? 0) > 0 ? '(₹${n['amount']})' : ''}', style: TextStyle(fontSize: 12, color: textPrimary)),
                                    )),
                              ],
                            ],
                          ),
                        ),
            ),
            if (d != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: border))),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        if (await widget.onAddDamage()) _load();
                      },
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Add Damage / Missing Charge'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => widget.onSendWarningEmail(
                        d,
                        defaultDesc: defaultDesc.isNotEmpty ? defaultDesc : null,
                        defaultAmount: defaultAmt > 0 ? defaultAmt : null,
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
                      icon: const Icon(Icons.email_outlined, size: 16),
                      label: const Text('Send Payment / Police Warning Email'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v, Color tp, Color ts) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          SizedBox(width: 110, child: Text(k, style: TextStyle(fontSize: 12, color: ts, fontWeight: FontWeight.w600))),
          Expanded(child: Text(v, style: TextStyle(fontSize: 12.5, color: tp, fontWeight: FontWeight.w700))),
        ]),
      );
}
