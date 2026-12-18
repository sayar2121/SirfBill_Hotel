import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/hotel_role.dart';
import '../../providers/theme_provider.dart';
import '../../services/windows_auto_updater.dart';
import '../../widgets/restaurant_module_card.dart';
import '../../widgets/exit_confirmation_dialog.dart';
import 'widgets/bento_dashboard_cards.dart';
import 'widgets/dashboard_components.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isCheckingUpdate = false;

  Future<void> _manualCheckUpdate() async {
    setState(() => _isCheckingUpdate = true);
    try {
      await WindowsAutoUpdater.checkAndShowUpdateIfAvailable(
        context,
        showFeedbackWhenLatest: true,
      );
    } finally {
      if (mounted) setState(() => _isCheckingUpdate = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        WindowsAutoUpdater.checkAndShowUpdateIfAvailable(context);
      }
    });
  }

  final List<ModuleCardData> _modules = const [
    ModuleCardData(
      indexText: '01',
      title: 'Hotel Admin / Owner',
      description: 'Dashboard, rooms, bookings, pricing, staff & analytics.',
      tags: ['Dashboard', 'Rooms', 'Bookings', 'Staff & Analytics'],
      icon: Icons.admin_panel_settings_rounded,
      primaryColor: Color(0xFF1E3A8A), // Deep Navy
      nextRoute: '/hotel-dashboard',
    ),
    ModuleCardData(
      indexText: '02',
      title: 'Front Desk / Reception',
      description: 'Reservations, check-in/out, room allocation & billing.',
      tags: ['Check-In/Out', 'Reservations', 'Billing'],
      icon: Icons.support_agent_rounded,
      primaryColor: Color(0xFF0F766E), // Teal
      nextRoute: '/hotel-dashboard',
    ),
    ModuleCardData(
      indexText: '03',
      title: 'Housekeeping',
      description: 'Room cleaning, room status, inspections & maintenance.',
      tags: ['Room Status', 'Inspections', 'Maintenance'],
      icon: Icons.cleaning_services_rounded,
      primaryColor: Color(0xFFD97706), // Amber
      nextRoute: '/hotel-dashboard',
    ),
    ModuleCardData(
      indexText: '04',
      title: 'Inventory / Storekeeper',
      description: 'Multi-store stock, batch & expiry, transfers, audits & consumption.',
      tags: ['Multi-Store Stock', 'Batch & Expiry', 'Transfers', 'Audits'],
      icon: Icons.inventory_2_rounded,
      primaryColor: Color(0xFF0284C7), // Sky blue
      nextRoute: '/inventory',
    ),
    ModuleCardData(
      indexText: '05',
      title: 'Accounts / Finance',
      description: 'Guest folios, charges, payments, refunds & reports.',
      tags: ['Guest Folios', 'Charges', 'Payments', 'Reports'],
      icon: Icons.account_balance_wallet_rounded,
      primaryColor: Color(0xFF7C3AED), // Royal purple
      nextRoute: '/hotel-dashboard',
    ),
  ];

  Future<void> _onModuleSelected(ModuleCardData module, bool isDark) async {
    if (module.isComingSoon) {
      showDialog(
        context: context,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.soup_kitchen_rounded, size: 48, color: module.primaryColor),
                const SizedBox(height: 24),
                Text(
                  'Kitchen Display (KDS)',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'KDS live board and station management are being connected for Phase 3.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: module.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Got it'),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      if (mounted) {
        // TODO: Re-enable Hotel Admin / Owner login flow before production (temporary bypass).
        // if (module.indexText == '01') {
        //   final prefs = await SharedPreferences.getInstance();
        //   await prefs.setString('selected_hotel_role', HotelRole.admin.id);
        //   if (mounted) {
        //     context.push(module.nextRoute, extra: HotelRole.admin);
        //   }
        //   return;
        // }
        final encodedRole = Uri.encodeComponent(module.title);
        final encodedRoute = Uri.encodeComponent(module.nextRoute);
        context.push(
          '/role_login?roleName=$encodedRole&nextRoute=$encodedRoute',
          extra: {
            'roleName': module.title,
            'themeColor': module.primaryColor,
            'nextRoute': module.nextRoute,
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        ExitConfirmationDialog.show(
          context: context,
          title: 'Exit SirfBill?',
          message: 'Are you sure you want to close and exit the application?',
          confirmText: 'Exit App',
          icon: Icons.power_settings_new_rounded,
        ).then((confirmed) {
          if (confirmed) {
            SystemNavigator.pop();
          }
        });
      },
      child: Scaffold(
        backgroundColor: isDark
            ? const Color(0xFF0B132B)
            : const Color(0xFFF1F8F5),
        body: SafeArea(
          child: CustomPaint(
            painter: DotGridPainter(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : const Color(0xFFD1E8DE),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final screenHeight = constraints.maxHeight;
                if (screenWidth < 200 || screenHeight < 140) {
                  return const SizedBox.shrink();
                }
                final isDesktop = screenWidth >= 960 && screenWidth >= screenHeight;
                final isMobile = screenWidth < 600;
                final isCompactHeight = screenHeight < 720;
                final horizontalPad = isDesktop ? 36.0 : (isMobile ? 14.0 : 24.0);

                final adminModule = _modules[0];
                final frontDesk = _modules[1];
                final housekeeping = _modules[2];
                final inventory = _modules[3];
                final accounts = _modules[4];

                final desktopBentoRow = Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left Largest Card: Hotel Admin / Owner with Logo
                    Expanded(
                      flex: 4,
                      child: AdminHeroCard(
                        data: adminModule,
                        isDark: isDark,
                        isMobile: false,
                        isCompactLayout: isCompactHeight,
                        activeModuleCount: _modules.length,
                        onTap: () => _onModuleSelected(adminModule, isDark),
                      ),
                    ),
                    const SizedBox(width: 18),

                    // Right Column: 2x2 Square Grid + Bottom Horizontal Hardware Card
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: BentoModuleCard(
                                    data: frontDesk,
                                    isDark: isDark,
                                    onTap: () => _onModuleSelected(frontDesk, isDark),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: BentoModuleCard(
                                    data: housekeeping,
                                    isDark: isDark,
                                    onTap: () => _onModuleSelected(housekeeping, isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 11),
                          Expanded(
                            flex: 3,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: BentoModuleCard(
                                    data: inventory,
                                    isDark: isDark,
                                    onTap: () => _onModuleSelected(inventory, isDark),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: BentoModuleCard(
                                    data: accounts,
                                    isDark: isDark,
                                    onTap: () => _onModuleSelected(accounts, isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 11),
                          BentoHardwareCard(isDark: isDark),
                        ],
                      ),
                    ),
                  ],
                );

                return Column(
                  children: [
                    // 1. Top Bar: Logo on top-left, Buy Hardware + Update checker + Theme toggle at top-right corner
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPad,
                        vertical: isMobile ? 4.0 : 6.0,
                      ),
                      child: DashboardTopBar(
                        isDark: isDark,
                        isMobile: isMobile,
                        isCheckingUpdate: _isCheckingUpdate,
                        onCheckUpdate: _manualCheckUpdate,
                        onToggleTheme: () => ref.read(themeProvider.notifier).toggleTheme(),
                      ),
                    ),

                    // 2. Bento Grid Content (Desktop fits viewport with no scroll; Tablet/Mobile scrolls)
                    if (isDesktop && !isCompactHeight)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPad,
                            vertical: 8.0,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 1440,
                                maxHeight: 760,
                              ),
                              child: desktopBentoRow,
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPad,
                            vertical: isMobile ? 6.0 : 12.0,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1440),
                              child: isDesktop
                                  ? SizedBox(height: 680, child: desktopBentoRow)
                                  : Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        AdminHeroCard(
                                          data: adminModule,
                                          isDark: isDark,
                                          isMobile: isMobile,
                                          isCompactLayout: isMobile,
                                          showBottomLogo: false,
                                          activeModuleCount: _modules.length,
                                          onTap: () => _onModuleSelected(adminModule, isDark),
                                        ),
                                        SizedBox(height: isMobile ? 14 : 18),
                                        if (screenWidth >= 460) ...[
                                          IntrinsicHeight(
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                Expanded(
                                                  child: BentoModuleCard(
                                                    data: frontDesk,
                                                    isDark: isDark,
                                                    isMobile: isMobile,
                                                    onTap: () => _onModuleSelected(frontDesk, isDark),
                                                  ),
                                                ),
                                                SizedBox(width: isMobile ? 12 : 16),
                                                Expanded(
                                                  child: BentoModuleCard(
                                                    data: housekeeping,
                                                    isDark: isDark,
                                                    isMobile: isMobile,
                                                    onTap: () => _onModuleSelected(housekeeping, isDark),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: isMobile ? 12 : 16),
                                          IntrinsicHeight(
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                Expanded(
                                                  child: BentoModuleCard(
                                                    data: inventory,
                                                    isDark: isDark,
                                                    isMobile: isMobile,
                                                    onTap: () => _onModuleSelected(inventory, isDark),
                                                  ),
                                                ),
                                                SizedBox(width: isMobile ? 12 : 16),
                                                Expanded(
                                                  child: BentoModuleCard(
                                                    data: accounts,
                                                    isDark: isDark,
                                                    isMobile: isMobile,
                                                    onTap: () => _onModuleSelected(accounts, isDark),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ] else ...[
                                          for (final mod in [frontDesk, housekeeping, inventory, accounts]) ...[
                                            BentoModuleCard(
                                              data: mod,
                                              isDark: isDark,
                                              isMobile: true,
                                              onTap: () => _onModuleSelected(mod, isDark),
                                            ),
                                            const SizedBox(height: 12),
                                          ],
                                        ],
                                        SizedBox(height: isMobile ? 14 : 16),
                                        BentoHardwareCard(
                                          isDark: isDark,
                                          isMobile: isMobile,
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),

                    // 3. Footer Branding inside SafeArea
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: isMobile ? 8 : (isCompactHeight ? 8 : 12),
                        horizontal: horizontalPad,
                      ),
                      child: DashboardFooter(
                        isDark: isDark,
                        isMobile: isMobile,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
