import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/features/events/presentation/pages/events_hub_page.dart';
import 'package:fluffy_drop/features/events/presentation/pages/spin_wheel_page.dart';
import 'package:fluffy_drop/features/gameplay/presentation/pages/gameplay_page.dart';
import 'package:fluffy_drop/features/home/presentation/pages/home_page.dart';
import 'package:fluffy_drop/features/level_select/presentation/pages/level_select_page.dart';
import 'package:fluffy_drop/features/settings/presentation/pages/settings_page.dart';
import 'package:fluffy_drop/features/shop/presentation/pages/shop_page.dart';
import 'package:fluffy_drop/features/splash/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.levels,
        builder: (_, __) => const LevelSelectPage(),
      ),
      GoRoute(
        path: '/play/:levelId',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['levelId']!);
          // Key forces a fresh GameplayBloc when advancing levels via go/push.
          return GameplayPage(key: ValueKey(id), levelId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.shop,
        builder: (_, __) => const ShopPage(),
      ),
      GoRoute(
        path: AppRoutes.events,
        builder: (_, __) => const EventsHubPage(),
      ),
      GoRoute(
        path: AppRoutes.spin,
        builder: (_, __) => const SpinWheelPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsPage(),
      ),
    ],
  );
}
