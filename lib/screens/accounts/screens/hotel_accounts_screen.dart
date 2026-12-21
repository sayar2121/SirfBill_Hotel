import 'package:material_ui/material_ui.dart';
import '../widgets/accounts_integrations_panel.dart';
import '../widgets/accounts_kpi_strip.dart';

class HotelAccountsScreen extends StatefulWidget {
  const HotelAccountsScreen({super.key});

  @override
  State<HotelAccountsScreen> createState() => _HotelAccountsScreenState();
}

class _HotelAccountsScreenState extends State<HotelAccountsScreen> {
  int _selectedModule = 0;

  static const _modules = [
    'Cashbook',
    'Bank Accounts',
    'Payments & Receipts',
    'Income Management',
    'Guest Ledger',
    'Supplier Ledger',
    'General Ledger',
    'Journal Entries',
    'Day Closing',
    'Bank Reconciliation',
    'Tax Reports',
    'Profit & Loss',
    'Balance Sheet',
    'Trial Balance',
    'Cost Centre Management',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final activeTitle = _modules[_selectedModule];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          AccountsKpiStrip(cardBg: cardBg, isDark: isDark),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_modules.length, (i) {
                final sel = _selectedModule == i;
                return InkWell(
                  onTap: () => setState(() => _selectedModule = i),
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF0F172A) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: sel ? const Color(0xFF0F172A) : borderColor),
                    ),
                    child: Text(
                      '${i + 1}. ${_modules[i]}',
                      style: TextStyle(fontSize: 12, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? Colors.white : null),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          _buildModuleTable(activeTitle, cardBg, borderColor, isDark),
          const SizedBox(height: 16),
          AccountsIntegrationsPanel(cardBg: cardBg, borderColor: borderColor, isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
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
                child: const Icon(Icons.account_balance_rounded, size: 22, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 12),
              const Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Accounts & Finance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('Ledgers, cashbook, tax reports, statements & live revenue integrations', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exported ${_modules[_selectedModule]}'))),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.download_rounded, size: 17),
            label: const Text('Export Statement', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleTable(String title, Color cardBg, Color borderColor, bool isDark) {
    final rows = _rowsForModule(_selectedModule);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, tableConstraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: tableConstraints.maxWidth),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                    headingRowHeight: 40,
                    dataRowMinHeight: 48,
                    dataRowMaxHeight: 48,
                    columns: const [
                      DataColumn(label: Text('REF / ACCOUNT', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('PARTICULARS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('CATEGORY', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('AMOUNT', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                      DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5))),
                    ],
                    rows: rows
                        .map((r) => DataRow(cells: [
                              DataCell(Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                              DataCell(Text(r.$2, style: const TextStyle(fontSize: 12.5))),
                              DataCell(Text(r.$3, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
                              DataCell(Text(r.$4, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5))),
                              DataCell(Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: const Color(0xFF16A34A).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                                child: Text(r.$5, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF16A34A))),
                              )),
                            ]))
                        .toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<(String, String, String, String, String)> _rowsForModule(int idx) {
    return switch (idx) {
      0 => const [
          ('CB-101', 'Front Desk Cash Collection', 'Cash Inflow', '₹45,200', 'Verified'),
          ('CB-102', 'Petty Cash — Housekeeping', 'Cash Outflow', '₹3,400', 'Approved'),
        ],
      1 => const [
          ('HDFC-8841', 'Primary Operating Account', 'Current A/C', '₹8,42,000', 'Active'),
          ('ICICI-2219', 'POS & UPI Settlement A/C', 'Merchant A/C', '₹3,18,500', 'Synced'),
        ],
      _ => [
          ('ACC-${100 + idx}', '${_modules[idx]} — Current Period', 'Hotel Ledger', '₹1,24,500', 'Reconciled'),
          ('ACC-${200 + idx}', '${_modules[idx]} — Tax & Adjustments', 'GST / Audit', '₹28,400', 'Posted'),
        ],
    };
  }
}
