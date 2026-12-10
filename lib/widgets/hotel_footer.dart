import 'package:flutter/material.dart';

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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Privacy Policy', style: TextStyle(fontSize: 11.5, color: textColor)),
              const SizedBox(width: 14),
              Text('Terms & Conditions', style: TextStyle(fontSize: 11.5, color: textColor)),
              const SizedBox(width: 14),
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
