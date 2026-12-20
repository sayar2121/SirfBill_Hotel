part of 'hotel_room_service_screen.dart';

mixin _HotelRoomServiceTableMixin on State<HotelRoomServiceScreen> {
  int get _selectedIdx;
  set _selectedIdx(int value);
  List<_ServiceReq> get _requests;
  void _openNewRequestDialog();

  Widget _buildTable(List<_ServiceReq> items, Color cardBg, Color borderColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerStyle = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 11.5,
      letterSpacing: 0.3,
      color: isDark ? Colors.white60 : const Color(0xFF64748B),
    );
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : const Color(0xFFF8FAFC),
                  ),
                  headingRowHeight: 42,
                  dataRowMinHeight: 54,
                  dataRowMaxHeight: 54,
                  dividerThickness: 0.6,
                  horizontalMargin: 16,
                  columnSpacing: 22,
                  columns: [
                    DataColumn(label: Text('REQ ID', style: headerStyle)),
                    DataColumn(label: Text('ROOM', style: headerStyle)),
                    DataColumn(label: Text('GUEST NAME', style: headerStyle)),
                    DataColumn(label: Text('SERVICE', style: headerStyle)),
                    DataColumn(label: Text('QTY', style: headerStyle)),
                    DataColumn(label: Text('STATUS', style: headerStyle)),
                    DataColumn(label: Text('TIME', style: headerStyle)),
                    DataColumn(label: Text('ACTION', style: headerStyle)),
                  ],
                  rows: items.map((r) {
                    final idx = _requests.indexOf(r);
                    final statusColor = _statusColor(r.status);
                    return DataRow(
                      selected: idx == _selectedIdx,
                      onSelectChanged: (_) =>
                          setState(() => _selectedIdx = idx),
                      cells: [
                        DataCell(Text(r.id,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 12.5))),
                        DataCell(_pill(r.room, const Color(0xFF2563EB))),
                        DataCell(Text(r.guest,
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w600))),
                        DataCell(Text(r.service,
                            style: const TextStyle(fontSize: 12.5))),
                        DataCell(Text('${r.qty}',
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w600))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text(r.status,
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: statusColor)),
                            ],
                          ),
                        )),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.schedule_rounded,
                                size: 13,
                                color: isDark
                                    ? Colors.white54
                                    : const Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Text(r.time, style: const TextStyle(fontSize: 12)),
                          ],
                        )),
                        DataCell(
                          OutlinedButton.icon(
                            onPressed: () => setState(() => _selectedIdx = idx),
                            icon:
                                const Icon(Icons.visibility_outlined, size: 14),
                            label: const Text('View',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: borderColor),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              minimumSize: const Size(0, 34),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailsPanel(_ServiceReq r, Color cardBg, Color borderColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subBg =
        isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);
    final statusColor = _statusColor(r.status);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.receipt_long_rounded,
                        size: 17, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Request Details',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => RoomServiceMenuDialog.show(context),
                    icon: const Icon(Icons.restaurant_menu_rounded, size: 16),
                    label: const Text('Menu',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _openNewRequestDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 9),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('New Request',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: subBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.hotel_rounded,
                      size: 22, color: Color(0xFF1D4ED8)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Room ${r.room}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15.5)),
                      const SizedBox(height: 2),
                      Text('${r.guest} • ${r.phone}',
                          style: const TextStyle(
                              fontSize: 11.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              color: statusColor, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(r.status,
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: statusColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Service Items',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: subBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.service,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    Text('Qty: ${r.qty}',
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xFF64748B))),
                  ],
                ),
                Text(r.amount,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('Special Request',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8)),
            child: Text(r.note, style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.print_outlined, size: 15),
                      label: const Text('Print Bill',
                          style: TextStyle(fontSize: 11.5)))),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => r.status = 'Completed'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white),
                  icon: const Icon(Icons.check_rounded, size: 15),
                  label:
                      const Text('Mark Done', style: TextStyle(fontSize: 11.5)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
