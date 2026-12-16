import 'package:daya_light/core/config/server_config_service.dart';
import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/network/dio_client.dart';
import 'package:daya_light/core/routing/app_routes.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/widgets/app_button.dart';
import 'package:daya_light/core/widgets/app_text_field.dart';
import 'package:daya_light/features/authentication/domain/repositories/auth_repository.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_state.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_state.dart';
import 'package:daya_light/features/stock_management/presentation/cubit/offline_sync_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  bool _testing = false;
  String? _testMessage;
  bool _testSuccess = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: sl<ServerConfigService>().getBaseUrl(),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveUrl() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final raw = _urlController.text.trim();
    await sl<ServerConfigService>().setBaseUrl(raw);
    final normalized = sl<ServerConfigService>().getBaseUrl();
    sl<DioClient>().updateBaseUrl(normalized);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Server address saved.')),
      );
    }
  }

  Future<void> _testConnection() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _testing = true;
      _testMessage = null;
    });
    try {
      final ok = await sl<AuthRepository>().checkHealth(
        overrideBaseUrl: _urlController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _testing = false;
          _testSuccess = ok;
          _testMessage = ok
              ? 'Server is reachable and healthy (UP).'
              : 'Server responded unexpectedly.';
        });
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _testing = false;
          _testSuccess = false;
          _testMessage = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _testing = false;
          _testSuccess = false;
          _testMessage = 'Could not connect to server.';
        });
      }
    }
  }

  Future<void> _logout() async {
    await context.read<RfidCubit>().disconnect();
    if (!mounted) return;
    await context.read<AuthCubit>().logout();
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Server Configuration
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Server Configuration',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _urlController,
                      label: 'Backend Server URL',
                      hint: 'http://169.58.105.116:8095',
                      prefixIcon: Icons.dns_outlined,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      validator: ServerConfigService.validateUrl,
                    ),
                    if (_testMessage != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _testMessage!,
                        style: TextStyle(
                          color: _testSuccess
                              ? AppColors.success
                              : AppColors.error,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Test',
                            isOutlined: true,
                            isLoading: _testing,
                            height: 46,
                            onPressed: _testConnection,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppButton(
                            label: 'Save',
                            height: 46,
                            onPressed: _saveUrl,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // RFID Reader
          BlocBuilder<RfidCubit, RfidState>(
            builder: (context, state) {
              return Card(
                child: ListTile(
                  leading: Icon(
                    Icons.nfc_rounded,
                    color: state.isConnected
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                  title: const Text('UHR2 RFID Reader'),
                  subtitle: Text(state.errorMessage ?? state.status.label),
                  trailing: TextButton(
                    onPressed: state.isConnected
                        ? context.read<RfidCubit>().disconnect
                        : context.read<RfidCubit>().connect,
                    child: Text(state.isConnected ? 'Disconnect' : 'Connect'),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),

          // Offline Queue
          BlocBuilder<OfflineSyncCubit, OfflineSyncState>(
            builder: (context, syncState) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: const Text('Pending Offline Updates'),
                  subtitle: Text(
                    syncState.lastMessage ??
                        '${syncState.pendingCount} item(s) waiting to sync',
                  ),
                  trailing: syncState.status == OfflineSyncStatus.syncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: syncState.pendingCount == 0
                              ? null
                              : () =>
                                  context.read<OfflineSyncCubit>().syncNow(),
                          child: const Text('Sync Now'),
                        ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),

          // Operator Details & Logout
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              if (authState is! AuthAuthenticated) {
                return const SizedBox.shrink();
              }
              final user = authState.user;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Operator Account',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text('Name: ${user.displayName}'),
                          Text('Username: ${user.username}'),
                          Text('Role: ${user.role}'),
                          Text(
                            'Warehouse: ${user.isAdmin ? 'All Locations' : (user.location ?? '—')}',
                          ),
                          Text(
                            'Permissions: ${user.permissions.isEmpty ? 'None' : user.permissions.join(', ')}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: 'Sign Out',
                    icon: Icons.logout_rounded,
                    backgroundColor: AppColors.error,
                    onPressed: _logout,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
