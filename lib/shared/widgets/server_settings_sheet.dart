import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/config/server_settings.dart';
import '../../core/theme/app_theme.dart';

/// Bottom sheet that lets the user see, test, and change the API address.
///
/// This is intentionally reachable from the login screen so a wrong address
/// does not leave the app stuck on "Tidak dapat terhubung ke server".
class ServerSettingsSheet extends StatefulWidget {
  const ServerSettingsSheet({super.key});

  @override
  State<ServerSettingsSheet> createState() => _ServerSettingsSheetState();
}

class _ServerSettingsSheetState extends State<ServerSettingsSheet> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<ServerSettings>().apiBaseUrl,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    FocusScope.of(context).unfocus();
    await context.read<ServerSettings>().test(_controller.text);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final settings = context.read<ServerSettings>();
    setState(() => _saving = true);
    final error = await settings.save(_controller.text);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _reset() async {
    final settings = context.read<ServerSettings>();
    await settings.reset();
    if (!mounted) return;
    _controller.text = AppConfig.defaultApiBaseUrl;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alamat server dikembalikan ke default.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ServerSettings>();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.claySoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.dns_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Server Kumi',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Atur alamat API yang dipakai aplikasi.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.url,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _test(),
                decoration: const InputDecoration(
                  labelText: 'Alamat server',
                  hintText: 'http://10.0.2.2:8000',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Emulator Android: http://10.0.2.2:8000\n'
                'Desktop / web: http://127.0.0.1:8000',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: AppSpacing.lg),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _StatusView(
                  key: ValueKey(
                    '${settings.testing}-${settings.health?.reachable}-'
                    '${settings.health?.databaseOk}-${settings.error}',
                  ),
                  settings: settings,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: settings.testing ? null : _test,
                      icon: settings.testing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering_rounded, size: 18),
                      label: Text(
                        settings.testing ? 'Menguji...' : 'Tes koneksi',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saving || settings.testing ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: settings.testing ? null : _reset,
                child: const Text('Pakai alamat default'),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Alamat aktif: ${settings.apiBaseUrl}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({super.key, required this.settings});

  final ServerSettings settings;

  @override
  Widget build(BuildContext context) {
    if (settings.testing) {
      return const SizedBox.shrink();
    }

    final health = settings.health;
    if (health == null) {
      final error = settings.error;
      if (error == null) return const SizedBox.shrink();
      return _StatusCard(
        color: AppColors.danger,
        icon: Icons.error_outline_rounded,
        title: 'Alamat belum valid',
        message: error,
      );
    }

    if (health.healthy) {
      final version = health.version;
      return _StatusCard(
        color: AppColors.accent,
        icon: Icons.check_circle_outline_rounded,
        title: 'Server siap',
        message: version == null
            ? 'API dan database terhubung.'
            : 'API dan database terhubung · v$version',
      );
    }

    if (health.reachable) {
      return _StatusCard(
        color: AppColors.warning,
        icon: Icons.warning_amber_rounded,
        title: 'Server terjangkau, database bermasalah',
        message: health.message ?? 'Coba lagi beberapa saat.',
      );
    }

    return _StatusCard(
      color: AppColors.danger,
      icon: Icons.cloud_off_rounded,
      title: 'Tidak dapat terhubung',
      message:
          health.message ??
          'Periksa alamat server dan pastikan backend berjalan.',
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.message,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600, color: color),
                ),
                const SizedBox(height: 2),
                Text(message, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
