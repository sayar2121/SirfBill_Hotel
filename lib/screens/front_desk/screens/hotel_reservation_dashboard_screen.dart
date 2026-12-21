import 'package:material_ui/material_ui.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/pms_reservation_models.dart';
import '../services/pms_reservation_service.dart';

class HotelReservationDashboardScreen extends StatefulWidget {
  const HotelReservationDashboardScreen({super.key});

  @override
  State<HotelReservationDashboardScreen> createState() => _HotelReservationDashboardScreenState();
}

class _HotelReservationDashboardScreenState extends State<HotelReservationDashboardScreen> {
  bool _loading = true;
  String? _error;
  List<PmsSourceAnalyticsItem> _sources = const [];
  int _totalBookings = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final propId = await HotelBuildingService.resolveDefaultPropertyId();
      final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
      final resolvedId = full?.propertyId ?? propId;
      if (resolvedId.isEmpty) {
        setState(() => _loading = false);
        return;
      }
      final results = await Future.wait([
        PmsReservationService.fetchSourceBreakdown(propertyId: resolvedId),
        PmsReservationService.fetchReservations(propertyId: resolvedId, limit: 1),
      ]);
      if (!mounted) return;
      setState(() {
        _sources = results[0] as List<PmsSourceAnalyticsItem>;
        _totalBookings = (results[1] as ({int total, int offset, int limit, List<PmsReservationSummary> reservations})).total;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = PmsReservationService.extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final totalRevenue = _sources.fold<double>(0, (s, item) => s + item.revenue);

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Reservation Dashboard & Source Analytics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary))),
              OutlinedButton.icon(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Text(_error!, style: const TextStyle(color: Color(0xFFDC2626)))
          else ...[
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _kpi('Total Reservations', '$_totalBookings', Icons.book_online_rounded, const Color(0xFF1E3A8A), cardBg, border, textPrimary, textSecondary),
                _kpi('Active Sources', '${_sources.length}', Icons.hub_outlined, const Color(0xFF0F766E), cardBg, border, textPrimary, textSecondary),
                _kpi('Total Revenue', '₹${totalRevenue.toStringAsFixed(0)}', Icons.payments_outlined, const Color(0xFF16A34A), cardBg, border, textPrimary, textSecondary),
              ],
            ),
            const SizedBox(height: 20),
            Text('Bookings by Source', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary)),
            const SizedBox(height: 10),
            if (_sources.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                child: const Center(child: Text('No source breakdown data yet.')),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _sources.map((s) {
                  return Container(
                    width: 220,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.source, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textPrimary)),
                        const SizedBox(height: 6),
                        Text('${s.count} booking(s)', style: TextStyle(fontSize: 12.5, color: textSecondary)),
                        Text('₹${s.revenue.toStringAsFixed(0)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F766E))),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ],
      ),
      ),
    );
  }

  Widget _kpi(String label, String val, IconData icon, Color color, Color cardBg, Color border, Color textPrimary, Color textSecondary) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Row(
        children: [
          CircleAvatar(radius: 19, backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color, size: 19)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary)),
                Text(label, style: TextStyle(fontSize: 11.5, color: textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
