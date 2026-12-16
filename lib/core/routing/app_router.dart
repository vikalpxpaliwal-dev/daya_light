import 'dart:async';

import 'package:daya_light/core/routing/app_routes.dart';
import 'package:daya_light/features/alerts/presentation/screens/alerts_screen.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_state.dart';
import 'package:daya_light/features/authentication/presentation/screens/login_screen.dart';
import 'package:daya_light/features/authentication/presentation/screens/splash_screen.dart';
import 'package:daya_light/features/bulk_verification/presentation/screens/bulk_verification_screen.dart';
import 'package:daya_light/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:daya_light/features/inventory/presentation/screens/inventory_search_screen.dart';
import 'package:daya_light/features/reports/presentation/screens/report_detail_screen.dart';
import 'package:daya_light/features/reports/presentation/screens/reports_screen.dart';
import 'package:daya_light/features/settings/presentation/screens/settings_screen.dart';
import 'package:daya_light/features/single_scan/presentation/screens/single_scan_screen.dart';
import 'package:daya_light/features/stock_management/presentation/screens/stock_management_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Stream<AuthState> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter(AuthCubit authCubit) {
  final refreshListenable = _AuthRefreshListenable(authCubit.stream);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final authState = authCubit.state;
      final location = state.matchedLocation;

      if (location == AppRoutes.settings) return null;

      if (authState is AuthInitial || authState is AuthLoading) {
        return location == AppRoutes.splash || location == AppRoutes.login
            ? null
            : AppRoutes.splash;
      }

      if (authState is AuthAuthenticated) {
        if (location == AppRoutes.splash || location == AppRoutes.login) {
          return AppRoutes.dashboard;
        }
        return null;
      }

      if (authState is AuthUnauthenticated || authState is AuthFailure) {
        return location == AppRoutes.login ? null : AppRoutes.login;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, _) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.singleScan,
        builder: (_, _) => const SingleScanScreen(),
      ),
      GoRoute(
        path: AppRoutes.bulkVerification,
        builder: (_, _) => const BulkVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.stockManagement,
        builder: (_, _) => const StockManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.inventory,
        builder: (_, _) => const InventorySearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.reports,
        builder: (_, _) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/reports/:type/:id',
        builder: (_, state) {
          final type = state.pathParameters['type'] ?? 'single';
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return ReportDetailScreen(type: type, reportId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.alerts,
        builder: (_, _) => const AlertsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
    ],
  );
}
