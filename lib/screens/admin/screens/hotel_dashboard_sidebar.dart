part of 'hotel_dashboard_screen.dart';

mixin _HotelDashboardSidebarMixin on ConsumerState<HotelDashboardScreen> {
  HotelRole get _activeRole;
  int get _selectedModuleIndex;
  set _selectedModuleIndex(int value);
  int get _reservationSubIndex;
  set _reservationSubIndex(int value);
  bool get _reservationsExpanded;
  set _reservationsExpanded(bool value);
  bool get _roomsExpanded;
  set _roomsExpanded(bool value);
  int get _roomsSubIndex;
  set _roomsSubIndex(int value);
  bool get _isSidebarExpanded;
  set _isSidebarExpanded(bool value);

  Widget _buildSidebar({required bool isDesktop, required bool isDark}) {
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white70 : const Color(0xFF475569);
    final showText = !isDesktop || _isSidebarExpanded;
    final allowedIndices = hotelAllowedModuleIndicesForRole(_activeRole);

    return Material(
      color: bg,
      child: Container(
        decoration: BoxDecoration(
            border: Border(right: BorderSide(color: borderColor))),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: showText ? 14 : 0, vertical: 12),
              decoration: BoxDecoration(
                color: _activeRole.color.withValues(alpha: isDark ? 0.14 : 0.06),
                border: Border(bottom: BorderSide(color: borderColor)),
              ),
              child: Row(
                mainAxisAlignment: showText ? MainAxisAlignment.start : MainAxisAlignment.center,
                children: [
                  Icon(_activeRole.icon, size: 20, color: _activeRole.color),
                  if (showText) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _activeRole.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: _activeRole.color),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                itemCount: allowedIndices.length,
                itemBuilder: (context, pos) {
                  final index = allowedIndices[pos];
                  final item = hotelModuleNavItems[index];
                  final isSelected = _selectedModuleIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Column(
                      children: [
                        _sidebarTile(
                          icon: item.icon,
                          label: item.title,
                          isSelected: isSelected,
                          showText: showText,
                          color: isSelected ? _activeRole.color : textColor,
                          selectedBg: _activeRole.color.withValues(alpha: 0.12),
                          shortcutHint: pos < 12 ? 'F${pos + 1}' : null,
                          trailing: (index == 1 || index == 3)
                              ? Icon(
                                  (index == 1
                                          ? _reservationsExpanded
                                          : _roomsExpanded)
                                      ? Icons.keyboard_arrow_down_rounded
                                      : Icons.keyboard_arrow_right_rounded,
                                  size: 18,
                                  color: isSelected
                                      ? _activeRole.color
                                      : textColor,
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              if (index == 1 && _selectedModuleIndex == 1) {
                                _reservationsExpanded = !_reservationsExpanded;
                              } else if (index == 3 &&
                                  _selectedModuleIndex == 3) {
                                _roomsExpanded = !_roomsExpanded;
                              } else {
                                _selectedModuleIndex = index;
                                if (index == 1) {
                                  _reservationSubIndex = 3;
                                  _reservationsExpanded = true;
                                } else if (index == 3) {
                                  _roomsExpanded = true;
                                } else if (isDesktop) {
                                  _isSidebarExpanded = false;
                                }
                              }
                            });
                            final base =
                                GoRouterState.of(context).matchedLocation;
                            String url = '$base?tab=${hotelTabForIndex(index)}';
                            // Include current sub-tab for modules that have them
                            if (index == 1) {
                              url +=
                                  '&subTab=${hotelSubTabForReservation(_reservationSubIndex)}';
                            } else if (index == 3) {
                              url +=
                                  '&subTab=${hotelSubTabForRooms(_roomsSubIndex)}';
                            }
                            context.go(url);
                            if (!isDesktop) Navigator.of(context).pop();
                          },
                        ),
                        if (index == 1 &&
                            isSelected &&
                            showText &&
                            _reservationsExpanded)
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 24, top: 2, bottom: 4),
                            child: Column(
                              children: [
                                _subMenuTile(
                                  label: 'Dashboard',
                                  active: _reservationSubIndex == 3,
                                  onTap: () =>
                                      setState(() => _reservationSubIndex = 3),
                                  subTab: hotelSubTabForReservation(3),
                                ),
                                _subMenuTile(
                                  label: 'All Bookings',
                                  active: _reservationSubIndex == 0,
                                  onTap: () =>
                                      setState(() => _reservationSubIndex = 0),
                                  subTab: hotelSubTabForReservation(0),
                                ),
                                _subMenuTile(
                                  label: 'New Reservation',
                                  active: _reservationSubIndex == 1,
                                  onTap: () =>
                                      setState(() => _reservationSubIndex = 1),
                                  subTab: hotelSubTabForReservation(1),
                                ),
                                _subMenuTile(
                                  label: 'Room Calendar',
                                  active: _reservationSubIndex == 2,
                                  onTap: () =>
                                      setState(() => _reservationSubIndex = 2),
                                  subTab: hotelSubTabForReservation(2),
                                ),
                              ],
                            ),
                          ),
                        if (index == 3 &&
                            isSelected &&
                            showText &&
                            _roomsExpanded)
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 24, top: 2, bottom: 4),
                            child: Column(
                              children: [
                                _subMenuTile(
                                  label: 'All Rooms',
                                  active: _roomsSubIndex == 0,
                                  onTap: () =>
                                      setState(() => _roomsSubIndex = 0),
                                  subTab: hotelSubTabForRooms(0),
                                ),
                                _subMenuTile(
                                  label: 'Room Calendar',
                                  active: _roomsSubIndex == 1,
                                  onTap: () =>
                                      setState(() => _roomsSubIndex = 1),
                                  subTab: hotelSubTabForRooms(1),
                                ),
                                _subMenuTile(
                                  label: 'Pricing Rules',
                                  active: _roomsSubIndex == 4,
                                  onTap: () =>
                                      setState(() => _roomsSubIndex = 4),
                                  subTab: hotelSubTabForRooms(4),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Divider(color: borderColor, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: _sidebarTile(
                icon: Icons.info_outline_rounded,
                label: 'About SirfBill',
                isSelected: false,
                showText: showText,
                color: textColor,
                selectedBg: Colors.transparent,
                onTap: () => AboutUsDialog.show(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: _sidebarTile(
                icon:
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                label: isDark ? 'Light Mode' : 'Dark Mode',
                isSelected: false,
                showText: showText,
                color: textColor,
                selectedBg: Colors.transparent,
                onTap: () => ref.read(themeProvider.notifier).toggleTheme(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: _sidebarTile(
                icon: Icons.logout_rounded,
                label: 'Switch Role / Exit',
                isSelected: false,
                showText: showText,
                color: const Color(0xFFEF4444),
                selectedBg: Colors.transparent,
                onTap: () => showHotelExitDialog(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _subMenuTile({
    required String label,
    required bool active,
    required VoidCallback onTap,
    String? subTab,
  }) {
    return HotelSubMenuTile(
      label: label,
      active: active,
      onTap: () {
        onTap();
        if (subTab != null) {
          final base = GoRouterState.of(context).matchedLocation;
          final tab = GoRouterState.of(context).uri.queryParameters['tab'];
          if (tab != null) {
            context.go('$base?tab=$tab&subTab=$subTab');
          }
        }
      },
    );
  }

  Widget _sidebarTile({
    required IconData icon,
    required String label,
    required bool isSelected,
    required bool showText,
    required Color color,
    required Color selectedBg,
    String? shortcutHint,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return HotelSidebarTile(
      icon: icon,
      label: label,
      isSelected: isSelected,
      showText: showText,
      color: color,
      selectedBg: selectedBg,
      shortcutHint: shortcutHint,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
