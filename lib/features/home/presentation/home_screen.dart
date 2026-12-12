import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/daily_progress_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_retry.dart';
import '../../../shared/widgets/task_card.dart';
import '../../../shared/widgets/kumi_mascot.dart';
import '../../../shared/widgets/kumi_speech_bubble.dart';
import '../../../shared/widgets/achievement_sheet.dart';
import '../../../shared/widgets/user_avatar.dart';
import 'home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeController>().load();
    });
  }

  Future<void> _toggle(TaskItem task) async {
    HapticFeedback.selectionClick();
    final controller = context.read<HomeController>();
    final gamification = await controller.toggleTask(task);
    if (!mounted) return;
    if (gamification == null) {
      final message = controller.error;
      if (message != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }

    for (final achievement in gamification.newAchievements) {
      await showAchievementSheet(context, achievement);
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Selamat pagi';
    if (hour >= 12 && hour < 18) return 'Selamat siang';
    if (hour >= 18 && hour < 22) return 'Selamat malam';
    return 'Halo';
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final profile = controller.profile;
    final now = DateTime.now();
    final firstName = (profile?.name.trim().isNotEmpty ?? false)
        ? profile!.name.trim().split(' ').first
        : 'teman';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.load(force: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.lg,
              AppSpacing.screenPadding,
              AppSpacing.xxl,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}, $firstName',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('EEEE, d MMMM', 'id_ID').format(now),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Profil',
                    onPressed: () => context.go('/profile'),
                    icon: UserAvatar(
                      name: profile?.name ?? 'K',
                      pictureUrl: profile?.pictureUrl,
                      radius: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (controller.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ErrorRetry(
                    message: controller.error!,
                    onRetry: controller.load,
                  ),
                ),
              KumiMascotCard(
                dialogText: controller.dialogText,
                showBubble: controller.dialogText != null,
                mood: controller.celebrating ? KumiMood.happy : KumiMood.idle,
                onTapMascot: () {
                  HapticFeedback.selectionClick();
                  controller.tapMascot();
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              if (controller.loading && profile == null)
                const Center(child: CircularProgressIndicator())
              else
                DailyProgressBar(
                  completed: controller.todayCompleted,
                  total: controller.todayTotal,
                ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Jadwal berikutnya',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () => context.go('/tasks'),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (!controller.loading && controller.upcomingTasks.isEmpty)
                const EmptyState(
                  title: 'Belum ada tugas hari ini',
                  message: 'Tambahkan satu tugas untuk memulai.',
                )
              else
                ...controller.upcomingTasks.map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: TaskCard(task: task, onToggle: () => _toggle(task)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
