part of 'admin_hardware_tab.dart';

mixin _AdminHardwareTablesMixin on State<AdminHardwareTab> {
  List<HardwareProduct> get _products;
  List<HardwareOrderModel> get _orders;
  Future<void> _handleSeedCatalog();
  Future<void> _handleDeleteProduct(HardwareProduct product);
  void _showAddProductDialog([HardwareProduct? product]);

  Widget _buildProductsTable(NumberFormat inFormat) {
    if (_products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined,
                size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('No hardware products found',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Seed the certified catalog or add a new hardware item.',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.cloud_download_rounded),
              label: const Text('Seed Official Catalog'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white),
              onPressed: _handleSeedCatalog,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          color: widget.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: widget.borderColor),
        ),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(widget.isDark
              ? const Color(0xFF0F172A)
              : const Color(0xFFF8FAFC)),
          columnSpacing: 20,
          horizontalMargin: 16,
          columns: const [
            DataColumn(
                label: Text('PRODUCT & MODEL',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('SKU / CATEGORY',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('PRICE & MRP',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('STOCK',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('WARRANTY',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('STATUS',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('ACTIONS',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          ],
          rows: _products.map((p) {
            return DataRow(
              cells: [
                // Product & Model
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${p.brand} • ${p.modelNumber.isNotEmpty ? p.modelNumber : 'Standard'}',
                          style: TextStyle(
                              fontSize: 10, color: widget.subtitleColor),
                        ),
                      ],
                    ),
                  ),
                ),
                // SKU / Category
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.sku,
                          style: const TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600)),
                      Text(p.categoryDisplay,
                          style: TextStyle(
                              fontSize: 10, color: widget.subtitleColor)),
                    ],
                  ),
                ),
                // Price & MRP
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(inFormat.format(p.price),
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF10B981))),
                          if (p.discountPercentage > 0) ...[
                            const SizedBox(width: 4),
                            Text('${p.discountPercentage}% OFF',
                                style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.orange)),
                          ],
                        ],
                      ),
                      Text(
                          'MRP: ${inFormat.format(p.mrp)} (GST ${p.taxRate.toStringAsFixed(0)}%)',
                          style: TextStyle(
                              fontSize: 10, color: widget.subtitleColor)),
                    ],
                  ),
                ),
                // Stock
                DataCell(
                  Text('${p.stockQuantity} units',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.stockQuantity > 5
                              ? const Color(0xFF10B981)
                              : Colors.red)),
                ),
                // Warranty
                DataCell(Text('${p.warrantyMonths} Months',
                    style: const TextStyle(fontSize: 11))),
                // Status
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color:
                            (p.isActive ? const Color(0xFF10B981) : Colors.grey)
                                .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(p.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: p.isActive
                                ? const Color(0xFF10B981)
                                : Colors.grey)),
                  ),
                ),
                // Actions
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit_rounded,
                              size: 16, color: Color(0xFF3B82F6)),
                          tooltip: 'Edit',
                          onPressed: () => _showAddProductDialog(p)),
                      IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 16, color: Colors.red),
                          tooltip: 'Deactivate',
                          onPressed: () => _handleDeleteProduct(p)),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOrdersTable(NumberFormat inFormat) {
    if (_orders.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text('No hardware purchase orders yet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(
                'Orders placed by restaurant branches will appear here with fulfillment status.',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          color: widget.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: widget.borderColor),
        ),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(widget.isDark
              ? const Color(0xFF0F172A)
              : const Color(0xFFF8FAFC)),
          columns: const [
            DataColumn(
                label: Text('ORDER #',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('PRODUCT & QTY',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('TOTAL PRICE',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('CONTACT & DESTINATION',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('STATUS',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
            DataColumn(
                label: Text('DISPATCH TRACKING',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          ],
          rows: _orders.map((o) {
            Color statusColor = const Color(0xFF3B82F6);
            if (o.status == 'DELIVERED') statusColor = const Color(0xFF10B981);
            if (o.status == 'SHIPPED') statusColor = Colors.orange;

            return DataRow(
              cells: [
                DataCell(Text(o.orderNumber,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace'))),
                DataCell(Text('${o.productName ?? 'Hardware'} (x${o.quantity})',
                    style: const TextStyle(fontSize: 12))),
                DataCell(Text(inFormat.format(o.totalPrice),
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981)))),
                DataCell(Text(
                    '${o.contactName} (${o.contactPhone})\n${o.city} - ${o.pincode}',
                    style: const TextStyle(fontSize: 11))),
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(o.status,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: statusColor)),
                  ),
                ),
                DataCell(Text(
                    o.trackingNumber != null
                        ? '${o.courierPartner ?? 'Courier'}: ${o.trackingNumber}'
                        : 'Processing',
                    style: const TextStyle(fontSize: 11))),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
