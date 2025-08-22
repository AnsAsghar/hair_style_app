import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/analytics/analytics_service.dart';
import '../core/config/env_config.dart';
import '../core/widgets/simple_debug_banner.dart';
import 'router.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.init();
  runApp(const ProviderScope(child: HairStyleApp()));
}

class HairStyleApp extends ConsumerWidget {
  const HairStyleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    // Track app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(analyticsControllerProvider.notifier)
          .trackEvent(AnalyticsEvent.appStart);
    });

    return SimpleDebugBanner(
      child: MaterialApp.router(
        title: 'Hair Style App',
        theme: buildDarkTheme(),
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
