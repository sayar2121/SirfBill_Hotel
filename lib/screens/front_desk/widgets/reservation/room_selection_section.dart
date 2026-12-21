import 'package:material_ui/material_ui.dart';
import '../reservation_form_widgets.dart';
import 'reservation_data.dart';

class RoomSelectionSection extends StatefulWidget {
  final List<Room> rooms;
  final String roomFilter;
  final Set<int> selectedRoomIndices;
  final ValueChanged<String> onRoomFilterChanged;
  final ValueChanged<int> onRoomSelectionChanged;
  final AnimationController animationController;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;

  const RoomSelectionSection({
    super.key,
    required this.rooms,
    required this.roomFilter,
    required this.selectedRoomIndices,
    required this.onRoomFilterChanged,
    required this.onRoomSelectionChanged,
    required this.animationController,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  State<RoomSelectionSection> createState() => _RoomSelectionSectionState();
}

class _RoomSelectionSectionState extends State<RoomSelectionSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
    _elevationAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  List<Room> get filteredRooms =>
      widget.rooms.where((r) => widget.roomFilter == 'All Rooms' || r.type == widget.roomFilter).toList();

  List<Room> get selectedRooms =>
      widget.selectedRoomIndices.map((i) => widget.rooms[i]).toList();

  @override
  Widget build(BuildContext context) {
    return ReservationSectionCard(
      title: 'Select Room(s)',
      icon: Icons.king_bed_outlined,
      cardBg: widget.cardBg,
      borderColor: widget.borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ['All Rooms', 'Standard', 'Deluxe', 'Suite', 'Premium'].map((f) {
                    return _AnimatedChoiceChip(
                      label: f,
                      selected: widget.roomFilter == f,
                      onSelected: (_) => widget.onRoomFilterChanged(f),
                      selectedColor: const Color(0xFF1D4ED8),
                      textStyle: TextStyle(
                        color: widget.roomFilter == f ? Colors.white : widget.textSecondary,
                        fontSize: 11.5,
                        fontWeight: widget.roomFilter == f ? FontWeight.w600 : FontWeight.normal,
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (widget.selectedRoomIndices.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${widget.selectedRoomIndices.length} room(s) selected',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1D4ED8),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: widget.animationController,
            builder: (context, child) {
              return SizedBox(
                height: 200,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredRooms.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final room = filteredRooms[i];
                    final realIdx = widget.rooms.indexOf(room);
                    final isSelected = widget.selectedRoomIndices.contains(realIdx);
                    return _AnimatedRoomCard(
                      room: room,
                      isSelected: isSelected,
                      onTap: () => widget.onRoomSelectionChanged(realIdx),
                      animationController: widget.animationController,
                      index: i,
                      textPrimary: widget.textPrimary,
                      textSecondary: widget.textSecondary,
                      cardBg: widget.cardBg,
                      borderColor: widget.borderColor,
                      hoverController: _hoverController,
                      elevationAnimation: _elevationAnimation,
                    );
                  },
                ),
              );
            },
          ),
          if (widget.selectedRoomIndices.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1D4ED8).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF1D4ED8).withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selected Rooms Summary',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                      color: widget.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: selectedRooms.map((r) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: widget.cardBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: widget.borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${r.no} (${r.type})', style: TextStyle(fontSize: 12, color: widget.textPrimary)),
                            const SizedBox(width: 6),
                            Text('₹${r.rate} × ${widget.rooms[0].no == '101' ? 2 : 1} nights',
                                style: TextStyle(fontSize: 11, color: widget.textSecondary)),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => widget.onRoomSelectionChanged(widget.rooms.indexOf(r)),
                              borderRadius: BorderRadius.circular(4),
                              child: Icon(Icons.close_rounded, size: 16, color: widget.textSecondary),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnimatedChoiceChip extends StatefulWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final Color selectedColor;
  final TextStyle textStyle;

  const _AnimatedChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    required this.selectedColor,
    required this.textStyle,
  });

  @override
  State<_AnimatedChoiceChip> createState() => _AnimatedChoiceChipState();
}

class _AnimatedChoiceChipState extends State<_AnimatedChoiceChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.selected) _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant _AnimatedChoiceChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      if (widget.selected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: ChoiceChip(
        label: Text(widget.label),
        selected: widget.selected,
        onSelected: widget.onSelected,
        selectedColor: widget.selectedColor,
        labelStyle: widget.textStyle,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(
          color: widget.selected ? widget.selectedColor : const Color(0xFFE2E8F0),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : Colors.white,
      ),
    );
  }
}

class _AnimatedRoomCard extends StatefulWidget {
  final Room room;
  final bool isSelected;
  final VoidCallback onTap;
  final AnimationController animationController;
  final int index;
  final Color textPrimary;
  final Color textSecondary;
  final Color cardBg;
  final Color borderColor;
  final AnimationController hoverController;
  final Animation<double> elevationAnimation;

  const _AnimatedRoomCard({
    required this.room,
    required this.isSelected,
    required this.onTap,
    required this.animationController,
    required this.index,
    required this.textPrimary,
    required this.textSecondary,
    required this.cardBg,
    required this.borderColor,
    required this.hoverController,
    required this.elevationAnimation,
  });

  @override
  State<_AnimatedRoomCard> createState() => _AnimatedRoomCardState();
}

class _AnimatedRoomCardState extends State<_AnimatedRoomCard> {
  @override
  Widget build(BuildContext context) {
    final delay = widget.index * 50;
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (context, child) {
        final animValue = Curves.easeOutCubic.transform(
          (widget.animationController.value - delay / 1000).clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, 30 * (1 - animValue)),
          child: Opacity(
            opacity: animValue,
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => widget.hoverController.forward(),
        onExit: (_) => widget.hoverController.reverse(),
        child: AnimatedBuilder(
          animation: widget.elevationAnimation,
          builder: (context, child) {
            return InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 170,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? const Color(0xFF1D4ED8).withValues(alpha: 0.08)
                      : widget.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: widget.isSelected ? const Color(0xFF1D4ED8) : widget.borderColor,
                    width: widget.isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: widget.elevationAnimation.value,
                      offset: Offset(0, widget.elevationAnimation.value / 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 66,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: widget.isSelected
                                  ? [const Color(0xFF1D4ED8), const Color(0xFF3B82F6)]
                                  : [const Color(0xFFE2E8F0), const Color(0xFFF1F5F9)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.hotel_rounded,
                              size: 26,
                              color: widget.isSelected ? Colors.white : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                        if (widget.isSelected)
                          const Positioned(
                            top: 5,
                            right: 5,
                            child: CircleAvatar(
                              radius: 9,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.check_rounded, size: 11, color: Color(0xFF1D4ED8)),
                            ),
                          ),
                        Positioned(
                          bottom: 5,
                          left: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.room.type,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(widget.room.no, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: widget.textPrimary)),
                    const SizedBox(height: 1),
                    Text(
                      'Floor ${widget.room.floor} • ${widget.room.capacity} guests',
                      style: TextStyle(fontSize: 9, color: widget.textSecondary),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 2,
                      runSpacing: 2,
                      children: widget.room.amenities.take(2).map((a) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(a, style: const TextStyle(fontSize: 7.5, color: Color(0xFF1D4ED8), fontWeight: FontWeight.w500)),
                        );
                      }).toList(),
                    ),
                    if (widget.room.amenities.length > 2)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          '+${widget.room.amenities.length - 2} more',
                          style: TextStyle(fontSize: 7.5, color: widget.textSecondary),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: widget.isSelected
                                  ? const Color(0xFF1D4ED8).withValues(alpha: 0.14)
                                  : const Color(0xFF16A34A).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              widget.isSelected ? 'Selected' : 'Available',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: widget.isSelected ? const Color(0xFF1D4ED8) : const Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: widget.cardBg,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: widget.borderColor),
                            ),
                            child: Text(
                              '₹${widget.room.rate}/night',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: widget.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}