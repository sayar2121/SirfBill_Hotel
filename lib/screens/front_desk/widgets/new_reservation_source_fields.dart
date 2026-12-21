import 'package:material_ui/material_ui.dart';
import '../models/pms_reservation_models.dart';

class NewReservationSourceFields extends StatelessWidget {
  final String source;
  final List<PmsPartnerOption> corporates;
  final List<PmsPartnerOption> agents;
  final List<PmsPartnerOption> otas;
  final List<PmsPartnerOption> groups;

  final String? selectedCorporateId;
  final String? selectedAgentId;
  final String? selectedOtaId;
  final String? selectedGroupId;
  final ValueChanged<String?> onCorporateChanged;
  final ValueChanged<String?> onAgentChanged;
  final ValueChanged<String?> onOtaChanged;
  final ValueChanged<String?> onGroupChanged;

  final TextEditingController callerNameCtrl;
  final TextEditingController callerPhoneCtrl;
  final TextEditingController callRefCtrl;
  final TextEditingController webBookingIdCtrl;
  final TextEditingController utmSourceCtrl;
  final TextEditingController otaBookingIdCtrl;
  final TextEditingController otaConfirmCtrl;
  final TextEditingController corpRateCtrl;
  final TextEditingController corpVoucherCtrl;
  final TextEditingController agentVoucherCtrl;
  final TextEditingController groupRateCtrl;
  final TextEditingController loyaltyDiscountCtrl;

  const NewReservationSourceFields({
    super.key,
    required this.source,
    required this.corporates,
    required this.agents,
    required this.otas,
    required this.groups,
    required this.selectedCorporateId,
    required this.selectedAgentId,
    required this.selectedOtaId,
    required this.selectedGroupId,
    required this.onCorporateChanged,
    required this.onAgentChanged,
    required this.onOtaChanged,
    required this.onGroupChanged,
    required this.callerNameCtrl,
    required this.callerPhoneCtrl,
    required this.callRefCtrl,
    required this.webBookingIdCtrl,
    required this.utmSourceCtrl,
    required this.otaBookingIdCtrl,
    required this.otaConfirmCtrl,
    required this.corpRateCtrl,
    required this.corpVoucherCtrl,
    required this.agentVoucherCtrl,
    required this.groupRateCtrl,
    required this.loyaltyDiscountCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return switch (source) {
      'Phone' => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _box(callerNameCtrl, 'Caller Name'),
            _box(callerPhoneCtrl, 'Caller Phone'),
            _box(callRefCtrl, 'Call Reference'),
          ],
        ),
      'Website' => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _box(webBookingIdCtrl, 'Website Booking ID'),
            _box(utmSourceCtrl, 'UTM Source'),
          ],
        ),
      'OTA' => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _dropdown('OTA Partner *', selectedOtaId, otas, onOtaChanged),
            _box(otaBookingIdCtrl, 'OTA Booking ID *'),
            _box(otaConfirmCtrl, 'OTA Confirmation #'),
          ],
        ),
      'Corporate' => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _dropdown('Corporate Account *', selectedCorporateId, corporates, onCorporateChanged),
            _box(corpRateCtrl, 'Contract Rate'),
            _box(corpVoucherCtrl, 'Voucher Number'),
          ],
        ),
      'TravelAgent' => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _dropdown('Travel Agent *', selectedAgentId, agents, onAgentChanged),
            _box(agentVoucherCtrl, 'Agent Voucher #'),
          ],
        ),
      'Group' => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _dropdown('Group Booking *', selectedGroupId, groups, onGroupChanged),
            _box(groupRateCtrl, 'Group Rate Override'),
          ],
        ),
      'RepeatGuest' => _box(loyaltyDiscountCtrl, 'Loyalty Discount (₹)'),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _box(TextEditingController ctrl, String label) {
    return SizedBox(
      width: 240,
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
      ),
    );
  }

  Widget _dropdown(
    String label,
    String? value,
    List<PmsPartnerOption> items,
    ValueChanged<String?> onChanged,
  ) {
    final validValue = items.any((i) => i.id == value) ? value : null;
    return SizedBox(
      width: 260,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: validValue,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
        items: items
            .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
