import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/stock_consumption_models.dart';
import '../services/stock_consumption_api_service.dart';
import '../widgets/inventory_header.dart';

part 'stock_consumption_lists.dart';

class StockConsumptionSection extends StatefulWidget {
  final String? outletId;
  const StockConsumptionSection({super.key, this.outletId});

  @override
  State<StockConsumptionSection> createState() =>
      _StockConsumptionSectionState();
}

class _StockConsumptionSectionState extends State<StockConsumptionSection> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _reasonFilter; // null = all, ORDER_CONSUMPTION, REVERSAL, WASTAGE
  bool _isDetailedLedgerView = false;
  StockConsumptionStreamData? _streamData;
  bool _isLoading = true;

  StockConsumptionStreamData get _safeData =>
      _streamData ??
      const StockConsumptionStreamData(
        isActive: true,
        totalRecords: 0,
        totalConsumptionInr: 0.0,
        totalReversalsInr: 0.0,
        totalWastageInr: 0.0,
        events: [],
        ledgerStream: [],
      );

  @override
  void initState() {
    super.initState();
    _loadStream();
  }

  @override
  void didUpdateWidget(covariant StockConsumptionSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.outletId != widget.outletId) {
      _loadStream();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStream() async {
    setState(() => _isLoading = true);
    try {
      final data = await StockConsumptionApiService.fetchConsumptionStream(
        outletId: widget.outletId,
        reason: _reasonFilter,
        search: _searchQuery,
      );
      if (mounted) {
        setState(() {
          _streamData = data;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredEvents = _safeData.events.where((e) {
      final q = _searchQuery.toLowerCase().trim();
      final matchQuery = q.isEmpty ||
          e.orderId.toLowerCase().contains(q) ||
          e.dishName.toLowerCase().contains(q);
      final matchReason = _reasonFilter == null || e.reason == _reasonFilter;
      return matchQuery && matchReason;
    }).toList();

    final filteredLedger = _safeData.ledgerStream.where((item) {
      final q = _searchQuery.toLowerCase().trim();
      final matchQuery = q.isEmpty ||
          item.orderNumber.toLowerCase().contains(q) ||
          item.dishName.toLowerCase().contains(q) ||
          item.ingredientName.toLowerCase().contains(q);
      final matchReason = _reasonFilter == null || item.reason == _reasonFilter;
      return matchQuery && matchReason;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactViewport =
            constraints.maxWidth < 650 || constraints.maxHeight < 680;
        final header = InventoryHeader(
          title: 'Stock Consumption Engine',
          subtitle:
              'Automatic ingredient deduction stream triggered when POS orders are KOT dispatched or settled',
          searchController: _searchController,
          onSearchChanged: (v) {
            _searchQuery = v;
            setState(() {});
          },
          searchHint: 'Search order ID, dish, or commodity...',
          onRefresh: _loadStream,
          trailing: _buildEngineStatusBadge(),
        );
        final summaryBanner = _buildMetricSummaryBanner(isDark);
        final filterBar = _buildFilterAndToggleBar(isDark);

        Widget buildContent({required bool shrinkWrap}) {
          if (_isLoading) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (_isDetailedLedgerView) {
            return filteredLedger.isEmpty
                ? _buildEmptyState(isDark)
                : _buildLedgerStreamList(filteredLedger, isDark,
                    shrinkWrap: shrinkWrap);
          }
          return filteredEvents.isEmpty
              ? _buildEmptyState(isDark)
              : _buildEventsList(filteredEvents, isDark,
                  shrinkWrap: shrinkWrap);
        }

        if (isCompactViewport) {
          return SingleChildScrollView(
            child: Column(
              children: [
                header,
                summaryBanner,
                filterBar,
                buildContent(shrinkWrap: true),
              ],
            ),
          );
        }

        return Column(
          children: [
            header,
            summaryBanner,
            filterBar,
            Expanded(child: buildContent(shrinkWrap: false)),
          ],
        );
      },
    );
  }

  Widget _buildEngineStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border:
            Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt, size: 16, color: Color(0xFF10B981)),
          SizedBox(width: 6),
          Text(
            'Auto-Deduction: ACTIVE',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF10B981)),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricSummaryBanner(bool isDark) {
    final totalRecordsLabel = '${_safeData.totalRecords} deductions';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 560) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: _buildSummaryCell(
                            'Consumed Stock',
                            '₹${_safeData.totalConsumptionInr.toStringAsFixed(2)}',
                            const Color(0xFF10B981),
                            isDark)),
                    _buildDivider(isDark),
                    Expanded(
                        child: _buildSummaryCell(
                            'Returned to Shelf',
                            '₹${_safeData.totalReversalsInr.toStringAsFixed(2)}',
                            const Color(0xFF3B82F6),
                            isDark)),
                  ],
                ),
                Divider(
                    height: 18,
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0)),
                Row(
                  children: [
                    Expanded(
                        child: _buildSummaryCell(
                            'Prep Wastage',
                            '₹${_safeData.totalWastageInr.toStringAsFixed(2)}',
                            const Color(0xFFEF4444),
                            isDark)),
                    _buildDivider(isDark),
                    Expanded(
                        child: _buildSummaryCell(
                            'Ledger Mutations',
                            totalRecordsLabel,
                            isDark ? Colors.white : const Color(0xFF0F172A),
                            isDark)),
                  ],
                ),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                  child: _buildSummaryCell(
                      'Consumed Stock',
                      '₹${_safeData.totalConsumptionInr.toStringAsFixed(2)}',
                      const Color(0xFF10B981),
                      isDark)),
              _buildDivider(isDark),
              Expanded(
                  child: _buildSummaryCell(
                      'Returned to Shelf',
                      '₹${_safeData.totalReversalsInr.toStringAsFixed(2)}',
                      const Color(0xFF3B82F6),
                      isDark)),
              _buildDivider(isDark),
              Expanded(
                  child: _buildSummaryCell(
                      'Prep Wastage',
                      '₹${_safeData.totalWastageInr.toStringAsFixed(2)}',
                      const Color(0xFFEF4444),
                      isDark)),
              _buildDivider(isDark),
              Expanded(
                  child: _buildSummaryCell(
                      'Ledger Mutations',
                      totalRecordsLabel,
                      isDark ? Colors.white : const Color(0xFF0F172A),
                      isDark)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
        height: 32,
        width: 1,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));
  }

  Widget _buildSummaryCell(
      String label, String value, Color color, bool isDark) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 11,
              color:
                  isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: color)),
        ),
      ],
    );
  }

  Widget _buildFilterAndToggleBar(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: Border(
            bottom: BorderSide(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFE2E8F0))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildFilterChip('All Events', null),
                _buildFilterChip('KOT Consumptions', 'ORDER_CONSUMPTION'),
                _buildFilterChip('Voids', 'REVERSAL'),
                _buildFilterChip('Wastage', 'WASTAGE'),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Audit View',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(width: 4),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: _isDetailedLedgerView,
                  activeThumbColor: const Color(0xFF10B981),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (v) => setState(() => _isDetailedLedgerView = v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? reason) {
    final isSelected = _reasonFilter == reason;
    return ChoiceChip(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      label: Text(label,
          style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onSelected: (_) {
        setState(() => _reasonFilter = reason);
        _loadStream();
      },
      selectedColor: const Color(0xFF10B981).withValues(alpha: 0.2),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.soup_kitchen_outlined,
                  size: 40, color: Color(0xFF10B981)),
            ),
            const SizedBox(height: 12),
            const Text(
              'No recipe consumptions recorded yet',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Text(
                'When orders are fired in POS or KDS, raw ingredient deductions will stream here in real time.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12.5,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                    height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
