import 'package:daya_light/core/constants/app_constants.dart';
import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/routing/app_router.dart';
import 'package:daya_light/core/theme/app_theme.dart';
import 'package:daya_light/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/stock_management/presentation/cubit/offline_sync_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const VirtualsphereInventoryApp());
}

class VirtualsphereInventoryApp extends StatefulWidget {
  const VirtualsphereInventoryApp({super.key});

  @override
  State<VirtualsphereInventoryApp> createState() =>
      _VirtualsphereInventoryAppState();
}

class _VirtualsphereInventoryAppState extends State<VirtualsphereInventoryApp>
    with WidgetsBindingObserver {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = createAppRouter(sl<AuthCubit>());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final alertsCubit = sl<AlertsCubit>();
    if (state == AppLifecycleState.resumed) {
      alertsCubit.startPolling();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      alertsCubit.stopPolling();
      sl<RfidCubit>().stopReading();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
        BlocProvider<RfidCubit>.value(value: sl<RfidCubit>()),
        BlocProvider<OfflineSyncCubit>.value(value: sl<OfflineSyncCubit>()),
        BlocProvider<AlertsCubit>.value(value: sl<AlertsCubit>()),
      ],
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
