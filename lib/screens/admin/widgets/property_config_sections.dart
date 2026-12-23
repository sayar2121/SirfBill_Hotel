import 'dart:convert';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _decodeCleanMap(String raw) {
  try {
    final decoded = jsonDecode(raw.trim());
    if (decoded is Map) {
      final out = Map<String, dynamic>.from(decoded);
      out.remove('additionalProp1');
      return out;
    }
  } catch (_) {}
  return {};
}

class PropertyConfigViewSections extends StatelessWidget {
  final Map<String, dynamic> cformConfig;
  final Map<String, dynamic> taxConfig;
  final Map<String, dynamic> cancellationPolicy;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const PropertyConfigViewSections({
    super.key,
    required this.cformConfig,
    required this.taxConfig,
    required this.cancellationPolicy,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final cf = Map<String, dynamic>.from(cformConfig)..remove('additionalProp1');
    final tx = Map<String, dynamic>.from(taxConfig)..remove('additionalProp1');
    final cp = Map<String, dynamic>.from(cancellationPolicy)..remove('additionalProp1');

    return Column(
      children: [
        _card(
          title: 'C-Form (FRRO) Configuration',
          icon: Icons.description_outlined,
          rows: [
            ('C-Form Enabled', cf['enabled'] == true ? 'Yes' : 'No'),
            ('FRRO Accommodation ID', (cf['frro_id'] ?? '').toString().isEmpty ? 'Not configured' : cf['frro_id'].toString()),
            ('State / District', [cf['state_code'], cf['district_code']].where((e) => (e ?? '').toString().isNotEmpty).join(' / ').ifEmpty('—')),
            ('Auto-Prompt for Foreign Guests', cf['auto_prompt_foreign_guests'] != false ? 'Yes' : 'No'),
          ],
        ),
        const SizedBox(height: 16),
        _card(
          title: 'Tax / GST Configuration',
          icon: Icons.receipt_long_outlined,
          rows: [
            ('GST Enabled', tx['gst_enabled'] != false ? 'Yes' : 'No'),
            ('Room GST (≤ ₹7,500)', '${tx['room_gst_low_pct'] ?? 12}%'),
            ('Room GST (> ₹7,500)', '${tx['room_gst_high_pct'] ?? 18}%'),
            ('Banquet / Service GST', '${tx['banquet_gst_pct'] ?? 18}%'),
            ('Service Charge', '${tx['service_charge_pct'] ?? 0}%'),
          ],
        ),
        const SizedBox(height: 16),
        _card(
          title: 'Cancellation Policy',
          icon: Icons.rule_outlined,
          rows: [
            ('Free Cancellation Window', '${cp['free_cancel_hours'] ?? 24} hours before check-in'),
            ('Late Cancellation Fee', '${cp['late_cancel_fee_pct'] ?? 50}%'),
            ('No-Show Charge', '${cp['no_show_fee_pct'] ?? 100}%'),
            ('Refund Window', '${cp['refund_days'] ?? 7} business days'),
          ],
        ),
      ],
    );
  }

  Widget _card({
    required String title,
    required IconData icon,
    required List<(String, String)> rows,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: rows
                .map((r) => SizedBox(
                      width: 240,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.$1, style: TextStyle(fontSize: 11.5, color: textSecondary)),
                          const SizedBox(height: 2),
                          Text(r.$2, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textPrimary)),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}

class PropertyConfigEditSections extends StatefulWidget {
  final TextEditingController cformCtrl;
  final TextEditingController taxCtrl;
  final TextEditingController cancelCtrl;
  final Color cardBg;
  final Color inputBg;
  final Color borderColor;

  const PropertyConfigEditSections({
    super.key,
    required this.cformCtrl,
    required this.taxCtrl,
    required this.cancelCtrl,
    required this.cardBg,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  State<PropertyConfigEditSections> createState() => _PropertyConfigEditSectionsState();
}

class _PropertyConfigEditSectionsState extends State<PropertyConfigEditSections> {
  late bool _cformEnabled;
  late bool _cformAutoPrompt;
  late final TextEditingController _frroIdCtrl;
  late final TextEditingController _stateCodeCtrl;
  late final TextEditingController _districtCodeCtrl;

  late bool _gstEnabled;
  late final TextEditingController _gstLowCtrl;
  late final TextEditingController _gstHighCtrl;
  late final TextEditingController _banquetGstCtrl;
  late final TextEditingController _serviceChargeCtrl;

  late int _freeCancelHours;
  late final TextEditingController _lateFeePctCtrl;
  late final TextEditingController _noShowPctCtrl;
  late final TextEditingController _refundDaysCtrl;

  @override
  void initState() {
    super.initState();
    final cf = _decodeCleanMap(widget.cformCtrl.text);
    _cformEnabled = cf['enabled'] == true;
    _cformAutoPrompt = cf['auto_prompt_foreign_guests'] != false;
    _frroIdCtrl = TextEditingController(text: (cf['frro_id'] ?? '').toString());
    _stateCodeCtrl = TextEditingController(text: (cf['state_code'] ?? '').toString());
    _districtCodeCtrl = TextEditingController(text: (cf['district_code'] ?? '').toString());

    final tx = _decodeCleanMap(widget.taxCtrl.text);
    _gstEnabled = tx['gst_enabled'] != false;
    _gstLowCtrl = TextEditingController(text: (tx['room_gst_low_pct'] ?? 12).toString());
    _gstHighCtrl = TextEditingController(text: (tx['room_gst_high_pct'] ?? 18).toString());
    _banquetGstCtrl = TextEditingController(text: (tx['banquet_gst_pct'] ?? 18).toString());
    _serviceChargeCtrl = TextEditingController(text: (tx['service_charge_pct'] ?? 0).toString());

    final cp = _decodeCleanMap(widget.cancelCtrl.text);
    _freeCancelHours = int.tryParse((cp['free_cancel_hours'] ?? 24).toString()) ?? 24;
    if (![0, 12, 24, 48, 72].contains(_freeCancelHours)) _freeCancelHours = 24;
    _lateFeePctCtrl = TextEditingController(text: (cp['late_cancel_fee_pct'] ?? 50).toString());
    _noShowPctCtrl = TextEditingController(text: (cp['no_show_fee_pct'] ?? 100).toString());
    _refundDaysCtrl = TextEditingController(text: (cp['refund_days'] ?? 7).toString());

    for (final c in [
      _frroIdCtrl, _stateCodeCtrl, _districtCodeCtrl,
      _gstLowCtrl, _gstHighCtrl, _banquetGstCtrl, _serviceChargeCtrl,
      _lateFeePctCtrl, _noShowPctCtrl, _refundDaysCtrl,
    ]) {
      c.addListener(_syncToControllers);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _frroIdCtrl, _stateCodeCtrl, _districtCodeCtrl,
      _gstLowCtrl, _gstHighCtrl, _banquetGstCtrl, _serviceChargeCtrl,
      _lateFeePctCtrl, _noShowPctCtrl, _refundDaysCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncToControllers() {
    widget.cformCtrl.text = jsonEncode({
      'enabled': _cformEnabled,
      'frro_id': _frroIdCtrl.text.trim(),
      'state_code': _stateCodeCtrl.text.trim(),
      'district_code': _districtCodeCtrl.text.trim(),
      'auto_prompt_foreign_guests': _cformAutoPrompt,
    });
    widget.taxCtrl.text = jsonEncode({
      'gst_enabled': _gstEnabled,
      'room_gst_low_pct': double.tryParse(_gstLowCtrl.text.trim()) ?? 12,
      'room_gst_high_pct': double.tryParse(_gstHighCtrl.text.trim()) ?? 18,
      'banquet_gst_pct': double.tryParse(_banquetGstCtrl.text.trim()) ?? 18,
      'service_charge_pct': double.tryParse(_serviceChargeCtrl.text.trim()) ?? 0,
    });
    widget.cancelCtrl.text = jsonEncode({
      'free_cancel_hours': _freeCancelHours,
      'late_cancel_fee_pct': double.tryParse(_lateFeePctCtrl.text.trim()) ?? 50,
      'no_show_fee_pct': double.tryParse(_noShowPctCtrl.text.trim()) ?? 100,
      'refund_days': int.tryParse(_refundDaysCtrl.text.trim()) ?? 7,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _section(
          title: 'C-Form (FRRO) Configuration',
          icon: Icons.description_outlined,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable FRRO C-Form Tracking', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              value: _cformEnabled,
              onChanged: (v) => setState(() { _cformEnabled = v; _syncToControllers(); }),
            ),
            Row(
              children: [
                Expanded(child: _field('FRRO Accommodation ID', _frroIdCtrl)),
                const SizedBox(width: 10),
                Expanded(child: _field('State Code', _stateCodeCtrl)),
                const SizedBox(width: 10),
                Expanded(child: _field('District Code', _districtCodeCtrl)),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Auto-prompt C-Form for Foreign Guests', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              value: _cformAutoPrompt,
              onChanged: (v) => setState(() { _cformAutoPrompt = v; _syncToControllers(); }),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _section(
          title: 'Tax / GST Configuration',
          icon: Icons.receipt_long_outlined,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable GST Calculation', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              value: _gstEnabled,
              onChanged: (v) => setState(() { _gstEnabled = v; _syncToControllers(); }),
            ),
            Row(
              children: [
                Expanded(child: _field('Room GST ≤ ₹7,500 (%)', _gstLowCtrl, numeric: true)),
                const SizedBox(width: 10),
                Expanded(child: _field('Room GST > ₹7,500 (%)', _gstHighCtrl, numeric: true)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _field('Banquet / Service GST (%)', _banquetGstCtrl, numeric: true)),
                const SizedBox(width: 10),
                Expanded(child: _field('Service Charge (%)', _serviceChargeCtrl, numeric: true)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _section(
          title: 'Cancellation Policy',
          icon: Icons.rule_outlined,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _freeCancelHours,
              decoration: InputDecoration(
                labelText: 'Free Cancellation Window',
                filled: true,
                fillColor: widget.inputBg,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: widget.borderColor)),
              ),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Non-refundable (0 hours)')),
                DropdownMenuItem(value: 12, child: Text('12 hours before check-in')),
                DropdownMenuItem(value: 24, child: Text('24 hours before check-in')),
                DropdownMenuItem(value: 48, child: Text('48 hours before check-in')),
                DropdownMenuItem(value: 72, child: Text('72 hours before check-in')),
              ],
              onChanged: (v) { if (v != null) setState(() { _freeCancelHours = v; _syncToControllers(); }); },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _field('Late Cancel Fee (%)', _lateFeePctCtrl, numeric: true)),
                const SizedBox(width: 10),
                Expanded(child: _field('No-Show Fee (%)', _noShowPctCtrl, numeric: true)),
                const SizedBox(width: 10),
                Expanded(child: _field('Refund Days', _refundDaysCtrl, numeric: true)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool numeric = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: widget.inputBg,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: widget.borderColor)),
      ),
    );
  }

  Widget _section({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: widget.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: widget.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, size: 18, color: const Color(0xFF1D4ED8)), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800))]),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}
