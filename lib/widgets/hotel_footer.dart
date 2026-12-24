import 'package:material_ui/material_ui.dart';
import '../screens/counter/widgets/about/about_policy_card.dart';
import '../screens/counter/widgets/about/about_us_policies.dart';

class HotelFooter extends StatelessWidget {
  const HotelFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white60 : const Color(0xFF64748B);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 6,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'SirfBill Hotel v1.0.0  •  Powered by Naiyo24',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: textColor),
          ),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: () => AboutLegalComplianceCard.showPolicyDialog(
                  context,
                  title: 'Privacy Policy',
                  content: AboutUsPolicies.privacyPolicy,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'Privacy Policy',
                    style: TextStyle(fontSize: 11.5, color: textColor, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: () => AboutLegalComplianceCard.showPolicyDialog(
                  context,
                  title: 'Terms & Conditions',
                  content: AboutUsPolicies.termsAndConditions,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'Terms & Conditions',
                    style: TextStyle(fontSize: 11.5, color: textColor, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 8, color: Color(0xFF16A34A)),
                  SizedBox(width: 5),
                  Text('All Systems Operational', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF16A34A))),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
