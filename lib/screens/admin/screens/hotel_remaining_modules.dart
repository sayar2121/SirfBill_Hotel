import 'package:material_ui/material_ui.dart';

class _KpiItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _KpiItem(this.label, this.value, this.icon, this.color);
}

class _ModuleTablePage extends StatefulWidget {
  final String title;
  final String subtitle;
  final String actionLabel;
  final List<_KpiItem> kpis;
  final List<String> columns;
  final List<List<String>> rows;

  const _ModuleTablePage({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.kpis,
    required this.columns,
    required this.rows,
  });

  @override
  State<_ModuleTablePage> createState() => _ModuleTablePageState();
}

class _ModuleTablePageState extends State<_ModuleTablePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final filtered = widget.rows.where((r) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return r.any((cell) => cell.toLowerCase().contains(q));
    }).toList();

    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final cols = width >= 900 ? 4 : (width >= 420 ? 2 : 1);
              final kpiWidth = (width - 12 * (cols - 1)) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: widget.kpis.map((k) {
                  return SizedBox(
                    width: kpiWidth,
                    child: Container(
                      padding: EdgeInsets.all(isMobile ? 14 : 16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: k.color.withValues(alpha: isDark ? 0.3 : 0.18)),
                        gradient: isDark
                            ? null
                            : LinearGradient(
                                colors: [Colors.white, k.color.withValues(alpha: 0.07)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        boxShadow: isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: k.color.withValues(alpha: 0.08),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: isMobile ? 18 : 20,
                            backgroundColor: k.color.withValues(alpha: 0.12),
                            child: Icon(k.icon, color: k.color, size: isMobile ? 18 : 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  k.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isMobile ? 16 : 18,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                                  ),
                                ),
                                Text(
                                  k.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                ),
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
          ),
          SizedBox(height: isMobile ? 14 : 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 560;
              final searchField = TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search ${widget.title}...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: cardBg,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
              );
              final actionBtn = ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${widget.actionLabel} — ready for backend integration.')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(widget.actionLabel),
              );

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    searchField,
                    const SizedBox(height: 10),
                    actionBtn,
                  ],
                );
              }

              return SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(width: 300, child: searchField),
                    actionBtn,
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isMobile ? 14 : 20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(widget.subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFF1E3A8A).withValues(alpha: isDark ? 0.2 : 0.05),
                          ),
                          columns: widget.columns
                              .map((c) => DataColumn(
                                    label: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ))
                              .toList(),
                          rows: filtered.map((r) {
                            return DataRow(
                              cells: List.generate(r.length, (i) {
                                final cell = r[i];
                                if (i == r.length - 1) {
                                  return DataCell(_statusPill(cell));
                                }
                                return DataCell(
                                  Text(
                                    cell,
                                    style: TextStyle(
                                      fontWeight: i == 0 ? FontWeight.w600 : FontWeight.normal,
                                    ),
                                  ),
                                );
                              }),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String text) {
    final lower = text.toLowerCase();
    final color = (lower.contains('active') ||
            lower.contains('in stock') ||
            lower.contains('present') ||
            lower.contains('completed') ||
            lower.contains('connected') ||
            lower.contains('paid') ||
            lower.contains('configured'))
        ? const Color(0xFF16A34A)
        : (lower.contains('low') || lower.contains('pending') || lower.contains('progress'))
            ? const Color(0xFFD97706)
            : const Color(0xFF1E3A8A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}


class HotelPurchaseScreen extends StatelessWidget {
  const HotelPurchaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ModuleTablePage(
      title: 'Purchase & Vendor Management',
      subtitle: 'Requisition → Approval → Purchase Order → GRN → Invoice → Payment',
      actionLabel: 'Create Purchase Order',
      kpis: [
        _KpiItem('Active Vendors', '32', Icons.local_shipping_outlined, Color(0xFF1E3A8A)),
        _KpiItem('Open POs', '6', Icons.receipt_long_outlined, Color(0xFFD97706)),
        _KpiItem('This Month Spend', '₹2,14,000', Icons.payments_outlined, Color(0xFF0F766E)),
        _KpiItem('Vendor Payable', '₹52,000', Icons.pending_actions_outlined, Color(0xFFDC2626)),
      ],
      columns: ['PO Number', 'Vendor', 'Department', 'Amount', 'Stage'],
      rows: [
        ['PO-401', 'Metro Cash & Carry', 'Kitchen & F&B', '₹34,500', 'GRN Completed'],
        ['PO-402', 'LinenCraft India', 'Housekeeping', '₹52,000', 'PO Approved'],
        ['PO-403', 'Sparkle Chemicals', 'Housekeeping', '₹12,800', 'Invoice Paid'],
      ],
    );
  }
}


class HotelStaffHrScreen extends StatelessWidget {
  const HotelStaffHrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ModuleTablePage(
      title: 'Staff & HR Management',
      subtitle: 'Employee profiles, departments, shift scheduling, attendance & payroll',
      actionLabel: 'Add Employee',
      kpis: [
        _KpiItem('Total Staff', '48', Icons.badge_outlined, Color(0xFF1E3A8A)),
        _KpiItem('Present Today', '44', Icons.check_circle_outline, Color(0xFF16A34A)),
        _KpiItem('On Leave', '4', Icons.event_busy_outlined, Color(0xFFD97706)),
        _KpiItem('Departments', '6', Icons.groups_outlined, Color(0xFF7C3AED)),
      ],
      columns: ['Emp ID', 'Name', 'Department', 'Shift', 'Attendance'],
      rows: [
        ['EMP-01', 'Vikram Joshi', 'Front Office', 'Morning (07:00 - 15:00)', 'Present'],
        ['EMP-02', 'Ramesh Kumar', 'Housekeeping', 'Morning (08:00 - 16:00)', 'Present'],
        ['EMP-03', 'Chef Arjun', 'Restaurant / KDS', 'Full Day', 'Present'],
        ['EMP-04', 'Neha Gupta', 'Accounts', 'General (10:00 - 18:00)', 'Present'],
      ],
    );
  }
}

class HotelChannelManagerScreen extends StatelessWidget {
  const HotelChannelManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ModuleTablePage(
      title: 'Channel Manager (OTA)',
      subtitle: 'Room availability, rate & reservation synchronization (Requires official OTA partner API)',
      actionLabel: 'Sync All Channels',
      kpis: [
        _KpiItem('Connected OTAs', '3 / 5', Icons.sync_alt_rounded, Color(0xFF16A34A)),
        _KpiItem('OTA Bookings (Month)', '142', Icons.book_online_outlined, Color(0xFF1E3A8A)),
        _KpiItem('Synced Inventory', '64 Rooms', Icons.hotel_outlined, Color(0xFF0F766E)),
        _KpiItem('Avg Commission', '16.0%', Icons.percent_rounded, Color(0xFFD97706)),
      ],
      columns: ['OTA Channel', 'Sync Status', 'Last Synced', 'Active Rooms', 'Commission'],
      rows: [
        ['Booking.com', 'Connected (Demo)', '2 mins ago', '64', '15%'],
        ['MakeMyTrip', 'Connected (Demo)', '5 mins ago', '64', '18%'],
        ['Goibibo', 'Connected (Demo)', '5 mins ago', '64', '18%'],
        ['Agoda', 'Pending API Key', '—', '0', '15%'],
        ['Airbnb', 'Pending API Key', '—', '0', '14%'],
      ],
    );
  }
}

class HotelDirectBookingScreen extends StatelessWidget {
  const HotelDirectBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ModuleTablePage(
      title: 'Direct Booking Engine',
      subtitle: 'Website booking widget, seasonal offers, promo codes & WhatsApp confirmations',
      actionLabel: 'Create Promo Code',
      kpis: [
        _KpiItem('Direct Bookings', '68', Icons.language_rounded, Color(0xFF0F766E)),
        _KpiItem('Active Promos', '3', Icons.local_offer_outlined, Color(0xFF7C3AED)),
        _KpiItem('Conversion Rate', '4.8%', Icons.trending_up_rounded, Color(0xFF16A34A)),
        _KpiItem('Commission Saved', '₹48,500', Icons.savings_outlined, Color(0xFF1E3A8A)),
      ],
      columns: ['Promo Code', 'Offer', 'Validity', 'Room Types', 'Status'],
      rows: [
        ['WELCOME15', '15% Off Direct Booking', '31 Dec 2026', 'All Categories', 'Active'],
        ['WEEKEND20', '20% Off Fri-Sun', '31 Dec 2026', 'Deluxe, Suite', 'Active'],
        ['CORP2026', 'Corporate Flat Rate', '31 Dec 2026', 'Standard, Premium', 'Active'],
      ],
    );
  }
}

class HotelMaintenanceScreen extends StatelessWidget {
  const HotelMaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ModuleTablePage(
      title: 'Maintenance Management',
      subtitle: 'Electrical, plumbing, AC servicing & automatic out-of-order room blocking',
      actionLabel: 'New Maintenance Ticket',
      kpis: [
        _KpiItem('Open Tickets', '2', Icons.build_circle_outlined, Color(0xFFD97706)),
        _KpiItem('Blocked Rooms', '1 (Room 103)', Icons.block_rounded, Color(0xFFDC2626)),
        _KpiItem('Completed (Week)', '14', Icons.task_alt_rounded, Color(0xFF16A34A)),
        _KpiItem('Monthly Cost', '₹18,200', Icons.currency_rupee_rounded, Color(0xFF1E3A8A)),
      ],
      columns: ['Ticket ID', 'Room / Area', 'Issue', 'Assigned To', 'Status'],
      rows: [
        ['MNT-501', 'Room 103', 'AC Cooling Issue (Room Blocked)', 'Suresh (Tech)', 'In Progress'],
        ['MNT-502', 'Floor 2 Corridor', 'LED Light Replacement', 'Manoj (Elec)', 'Completed'],
        ['MNT-503', 'Room 205', 'Bathroom Tap Leak', 'Raju (Plumber)', 'Pending'],
      ],
    );
  }
}

class HotelReportsScreen extends StatelessWidget {
  const HotelReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ModuleTablePage(
      title: 'Reports & Analytics',
      subtitle: 'Occupancy, Revenue, ADR, RevPAR, GST, Cashier & Profit & Loss reports',
      actionLabel: 'Export All Reports',
      kpis: [
        _KpiItem('Occupancy', '78.1%', Icons.pie_chart_outline, Color(0xFF0F766E)),
        _KpiItem('ADR', '₹4,125', Icons.trending_up_rounded, Color(0xFF1E3A8A)),
        _KpiItem('RevPAR', '₹3,222', Icons.analytics_outlined, Color(0xFF7C3AED)),
        _KpiItem('GST Collected', '₹1,18,400', Icons.receipt_long_outlined, Color(0xFF16A34A)),
      ],
      columns: ['Report Name', 'Period', 'Key Metric', 'Format'],
      rows: [
        ['Daily Occupancy Report', 'Today', '78.1% (50/64 Rooms)', 'PDF / Excel'],
        ['ADR & RevPAR Summary', 'This Month', 'ADR ₹4,125 • RevPAR ₹3,222', 'PDF / Excel'],
        ['GST & Tax Collection', 'This Month', '₹1,18,400 GST Collected', 'PDF / Excel'],
        ['Department-wise Revenue', 'This Month', 'Rooms + F&B + Banquet', 'PDF / Excel'],
      ],
    );
  }
}
