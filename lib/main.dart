import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'theme/hotel_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'providers/theme_provider.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/auth_service.dart';
import 'config/api_constants.dart';
import 'widgets/app_zoom_wrapper.dart';
import 'utils/web_platform.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb && kDebugMode) {
    try {
      debugDefaultTargetPlatformOverride = getSafeWebPlatform();
    } catch (_) {}
  }
  PaintingBinding.instance.imageCache.maximumSize = 1000;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 250 << 20; // 250 MB
  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {}
  await ApiConstants.init();
  // On desktop native (EXE/macOS), clear prior runtime session so closing app requires login
  if (!kIsWeb) {
    await AuthService.logout();
  }
  runApp(const ProviderScope(child: SirfBillApp()));
}

class SirfBillApp extends ConsumerStatefulWidget {
  const SirfBillApp({super.key});

  @override
  ConsumerState<SirfBillApp> createState() => _SirfBillAppState();
}

class _SirfBillAppState extends ConsumerState<SirfBillApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onExitRequested: () async {
        if (!kIsWeb) {
          await AuthService.logout();
        }
        return AppExitResponse.exit;
      },
      onDetach: () {
        if (!kIsWeb) {
          AuthService.logout();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    const noSwipePageTransitionsTheme = PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      },
    );

    return MaterialApp.router(
      title: 'SirfBill Hotel',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      themeMode: themeMode,
      theme: HotelTheme.light(noSwipePageTransitionsTheme),
      darkTheme: HotelTheme.dark(noSwipePageTransitionsTheme),
      routerConfig: goRouter,
      builder: (context, child) =>
          child != null ? AppZoomWrapper(child: child) : const SizedBox.shrink(),
    );
  }
}
