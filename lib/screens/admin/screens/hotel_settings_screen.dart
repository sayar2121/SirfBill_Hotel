import 'package:material_ui/material_ui.dart';

class HotelSettingsScreen extends StatefulWidget {
  final int initialSection;
  const HotelSettingsScreen({super.key, this.initialSection = 0});

  @override
  State<HotelSettingsScreen> createState() => _HotelSettingsScreenState();
}

class _HotelSettingsScreenState extends State<HotelSettingsScreen> {
  late int _selectedIdx;
  final Map<int, TextEditingController> _primaryCtrls = {};
  final Map<int, TextEditingController> _notesCtrls = {};
  final Map<int, bool> _enabledMap = {};

  @override
  void initState() {
    super.initState();
    _selectedIdx = widget.initialSection.clamp(0, _sections.length - 1);
    for (var i = 0; i < _sections.length; i++) {
      _primaryCtrls[i] = TextEditingController(text: _sections[i].$3);
      _notesCtrls[i] = TextEditingController(text: 'Configured for Grand SirfBill Hotel');
      _enabledMap[i] = true;
    }
  }

  @override
  void dispose() {
    for (final c in _primaryCtrls.values) {
      c.dispose();
    }
    for (final c in _notesCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  static const _sections = [
    ('Hotel Profile', Icons.apartment_rounded, 'Hotel name, GSTIN, contact, address & logo'),
    ('Property Configuration', Icons.tune_rounded, 'Currency (INR), timezone, fiscal year & defaults'),
    ('Multiple Branches', Icons.account_tree_rounded, 'Manage Kolkata Main, Salt Lake & Airport branches'),
    ('Multiple Buildings', Icons.domain_rounded, 'Main Tower, Heritage Wing & Banquet Annexe'),
    ('Multiple Floors', Icons.layers_rounded, 'Ground Floor to 4th Floor mapping'),
    ('Room Types', Icons.bed_rounded, 'Standard, Deluxe, Suite & Premium categories'),
    ('Tax Configuration', Icons.percent_rounded, 'GST 12% (< ₹7,500) & 18% (>= ₹7,500)'),
    ('Invoice Templates', Icons.receipt_long_rounded, 'A4 Tax Invoice, Thermal 80mm & Folio formats'),
    ('Payment Modes', Icons.payments_rounded, 'Cash, UPI / QR, Credit/Debit Card, Bank & Corporate'),
    ('Cancellation Policies', Icons.event_busy_rounded, 'Free before 24h, 50% within 24h, 100% no-show'),
    ('Check-In / Check-Out Timings', Icons.schedule_rounded, 'Check-in 12:00 PM • Check-out 11:00 AM'),
    ('User Roles', Icons.admin_panel_settings_rounded, 'Admin, Front Desk, Housekeeping, Accounts, Inventory'),
    ('Permissions', Icons.verified_user_rounded, 'Role-based module & action access matrix'),
    ('Audit Logs', Icons.history_rounded, 'Track login, tariff edits, refunds & check-outs'),
    ('Notification Settings', Icons.notifications_active_rounded, 'WhatsApp, SMS & Email booking alerts'),
    ('Backup Settings', Icons.cloud_done_rounded, 'Automated daily cloud backup at 02:00 AM'),
    ('Integration Settings', Icons.hub_rounded, 'OTA Channel Manager, Payment Gateway & Accounting'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildKpis(cardBg, isDark),
          const SizedBox(height: 16),
          _buildDetailCard(cardBg, borderColor, subBg),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.settings_rounded, size: 22, color: Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Settings & Administration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Property, branches, taxes, roles, permissions, backups & integrations', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Saved ${_sections[_selectedIdx].$1} settings')),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.save_outlined, size: 17),
          label: const Text('Save Settings', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildKpis(Color cardBg, bool isDark) {
    const kpis = [
      ('Branches', '3 Active', Icons.apartment_rounded, Color(0xFF1D4ED8)),
      ('Login Roles', '6 Unified', Icons.admin_panel_settings_rounded, Color(0xFF0F766E)),
      ('Tax Slabs', '12% / 18%', Icons.percent_rounded, Color(0xFF7C3AED)),
      ('Auto Backup', 'Daily 02:00 AM', Icons.cloud_done_rounded, Color(0xFF16A34A)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = ((constraints.maxWidth - 36) / 4).clamp(180.0, 320.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: kpis.map((k) {
            return SizedBox(
              width: w,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: k.$4.withValues(alpha: isDark ? 0.3 : 0.18)),
                  gradient: isDark
                      ? null
                      : LinearGradient(
                          colors: [Colors.white, k.$4.withValues(alpha: 0.07)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  boxShadow: isDark
                      ? null
                      : [BoxShadow(color: k.$4.withValues(alpha: 0.08), blurRadius: 14, offset: const Offset(0, 4))],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: k.$4.withValues(alpha: 0.12),
                      child: Icon(k.$3, color: k.$4, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          Text(k.$2, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDetailCard(Color cardBg, Color borderColor, Color subBg) {
    final s = _sections[_selectedIdx];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(color: const Color(0xFF1D4ED8).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(s.$2, size: 20, color: const Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    Text(s.$3, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 26),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    value: _enabledMap[_selectedIdx] ?? true,
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: const Color(0xFF16A34A),
                    title: const Text('Module Active & Enabled', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    onChanged: (v) => setState(() => _enabledMap[_selectedIdx] = v),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _primaryCtrls[_selectedIdx],
                  decoration: InputDecoration(
                    labelText: 'Primary Configuration',
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrls[_selectedIdx],
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Additional Details / Policy Notes',
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
