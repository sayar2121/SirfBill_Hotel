import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/hardware_product_model.dart';
import '../../../services/hardware/hardware_service.dart';
import '../../../widgets/app_skeletons.dart';
import 'admin_hardware_dialogs.dart';
import '../../../../widgets/app_toast.dart';

part 'admin_hardware_tables.dart';

class AdminHardwareTab extends StatefulWidget {
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;

  const AdminHardwareTab({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.isDark,
  });

  @override
  State<AdminHardwareTab> createState() => _AdminHardwareTabState();
}

class _AdminHardwareTabState extends State<AdminHardwareTab>
    with _AdminHardwareTablesMixin {
  int _currentViewIndex = 0; // 0: Products Table, 1: Orders Table
  @override
    List<HardwareProduct> _products = [];
  @override
    List<HardwareOrderModel> _orders = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'ALL';
  String _searchQuery = '';

  final List<String> _categoryFilters = [
    'ALL',
    'PRINTER',
    'POS_TERMINAL',
    'HANDHELD_PDA',
    'KDS_DISPLAY',
    'CASH_DRAWER',
    'SCANNER',
    'PAPER_ROLLS',
  ];

  @override
  void initState() {
    super.initState();
    _loadHardwareData();
  }

  Future<void> _loadHardwareData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final products = await HardwareService.fetchProducts(
        category: _selectedCategory,
        search: _searchQuery,
      );
      final orders = await HardwareService.fetchOrders();
      if (mounted) {
        setState(() {
          _products = products;
          _orders = orders;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
    Future<void> _handleSeedCatalog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.inventory_2_rounded, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Text('Seed Certified Hardware Catalog'),
          ],
        ),
        content: const Text(
          'This will populate the database with certified restaurant hardware products (80mm KOT Printers, Dual-Screen Touch Terminals, Handheld Waiter POS, Electronic Cash Drawers, Scanners, and Paper Rolls).\n\nContinue?',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Seed Catalog'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      await HardwareService.seedCatalog();
      await _loadHardwareData();
      if (mounted) {
        AppToast.success(context, 'Hardware catalog seeded successfully!');
      }
    }
  }

  @override
    Future<void> _handleDeleteProduct(HardwareProduct product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate Hardware Product'),
        content: Text(
            'Are you sure you want to remove "${product.name}" from public listing?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ok = await HardwareService.deleteProduct(product.id);
      if (ok) {
        _loadHardwareData();
        if (mounted) {
          AppToast.warning(context, 'Product deactivated.');
        }
      }
    }
  }

  @override
    void _showAddProductDialog([HardwareProduct? product]) {
    showDialog(
      context: context,
      builder: (ctx) => AddEditHardwareProductDialog(
        existingProduct: product,
        onSaved: _loadHardwareData,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inFormat =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Column(
      children: [
        // Top Action Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: widget.cardBg,
            border: Border(bottom: BorderSide(color: widget.borderColor)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Buy Hardware & Equipment Marketplace',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: widget.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Certified thermal printers, touch terminals, cash drawers & restaurant POS supplies',
                        style: TextStyle(
                            fontSize: 12, color: widget.subtitleColor),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    children: [
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(
                              value: 0,
                              label: Text('Products Catalog'),
                              icon: Icon(Icons.table_chart_rounded, size: 16)),
                          ButtonSegment(
                              value: 1,
                              label: Text('Orders & Inquiries'),
                              icon:
                                  Icon(Icons.local_shipping_rounded, size: 16)),
                        ],
                        selected: {_currentViewIndex},
                        onSelectionChanged: (val) =>
                            setState(() => _currentViewIndex = val.first),
                        style: SegmentedButton.styleFrom(
                          selectedBackgroundColor:
                              const Color(0xFF10B981).withValues(alpha: 0.15),
                          selectedForegroundColor: const Color(0xFF10B981),
                        ),
                      ),
                      OutlinedButton.icon(
                        icon:
                            const Icon(Icons.cloud_download_rounded, size: 16),
                        label: const Text('Seed Catalog'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF10B981),
                          side: const BorderSide(color: Color(0xFF10B981)),
                        ),
                        onPressed: _handleSeedCatalog,
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('List New Product'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => _showAddProductDialog(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Search & Filter row
              if (_currentViewIndex == 0)
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 38,
                        child: TextField(
                          onChanged: (val) {
                            _searchQuery = val;
                            _loadHardwareData();
                          },
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search, size: 18),
                            hintText: 'Search by product name, SKU or model...',
                            hintStyle: const TextStyle(fontSize: 12),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            filled: true,
                            fillColor: widget.isDark
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFF1F5F9),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categoryFilters.map((cat) {
                            final isSel = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(cat.replaceAll('_', ' '),
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSel
                                            ? FontWeight.bold
                                            : FontWeight.normal)),
                                selected: isSel,
                                onSelected: (_) {
                                  setState(() => _selectedCategory = cat);
                                  _loadHardwareData();
                                },
                                selectedColor: const Color(0xFF10B981)
                                    .withValues(alpha: 0.2),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        // Main Content Area
        Expanded(
          child: _isLoading
              ? const SingleChildScrollView(child: AppTableSkeleton(rows: 6, columns: 5))
              : _error != null
                  ? _buildErrorView()
                  : _currentViewIndex == 0
                      ? _buildProductsTable(inFormat)
                      : _buildOrdersTable(inFormat),
        ),
      ],
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: Colors.red),
            const SizedBox(height: 12),
            const Text('Failed to load hardware data',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white),
              onPressed: _loadHardwareData,
            ),
          ],
        ),
      ),
    );
  }
}
