import 'package:flutter/foundation.dart';

import '../../../core/models/models.dart';
import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../tasks/data/task_repository.dart';

class HomeController extends ChangeNotifier {
  HomeController({required this._repository, required this._auth});

  final TaskRepository _repository;
  final AuthController _auth;

  UserProfile? _profile;
  List<TaskItem> _tasks = const [];
  String? _dialogText;
  int? _lastDialogId;
  bool _loading = false;
  String? _error;
  bool _celebrating = false;
  bool _disposed = false;
  DateTime? _loadedAt;

  static const _cacheTtl = Duration(seconds: 30);

  UserProfile? get profile => _profile;
  List<TaskItem> get tasks => _tasks;
  String? get dialogText => _dialogText;
  bool get loading => _loading;
  String? get error => _error;
  bool get celebrating => _celebrating;
  bool get hasData => _profile != null;

  int get todayTotal => _tasks.length;
  int get todayCompleted => _tasks.where((task) => task.isCompleted).length;

  List<TaskItem> get upcomingTasks {
    final pending = _tasks.where((task) => !task.isCompleted).toList()
      ..sort((a, b) => a.dueTime.compareTo(b.dueTime));
    return pending.take(3).toList();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load({bool force = false}) async {
    if (!force &&
        _loadedAt != null &&
        DateTime.now().difference(_loadedAt!) < _cacheTtl) {
      return;
    }

    _loading = true;
    _error = null;
    _notify();

    try {
      final today = DateTime.now();
      final results = await Future.wait([
        _repository.fetchProfile(),
        _repository.fetchTasks(date: today),
      ]);
      _profile = results[0] as UserProfile;
      _tasks = results[1] as List<TaskItem>;
      _loadedAt = DateTime.now();
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await _auth.handleExpiredSession();
      } else {
        _error = error.message;
      }
    } on NetworkException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> tapMascot() async {
    final dialogContext = _resolveContext();
    try {
      final dialog = await _repository.fetchDialog(
        context: dialogContext,
        excludeId: _lastDialogId,
      );
      _lastDialogId = dialog.id;
      _dialogText = dialog.text;
    } catch (_) {
      _dialogText = _fallbackDialog(dialogContext);
    }
    _notify();
  }

  String _resolveContext() {
    if (_celebrating) return 'task_done';
    if (_tasks.isEmpty) return 'idle';
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'morning';
    if (hour >= 12 && hour < 18) return 'afternoon';
    return 'night';
  }

  String _fallbackDialog(String dialogContext) {
    switch (dialogContext) {
      case 'morning':
        return 'Selamat pagi! Hari ini kita mulai pelan-pelan, ya.';
      case 'afternoon':
        return 'Setengah hari sudah lewat. Satu langkah kecil masih berarti.';
      case 'night':
        return 'Waktunya istirahat. Besok kita coba lagi, ya.';
      case 'task_done':
        return 'Yeay! Satu tugas selesai. Aku bangga sama kamu!';
      default:
        return 'Belum ada tugas hari ini. Mau tambah satu?';
    }
  }

  Future<GamificationResult?> toggleTask(TaskItem task) async {
    final previousTasks = _tasks;
    final wasCompleted = task.isCompleted;
    final optimistic = task.copyWith(
      isCompleted: !wasCompleted,
      completedAt: wasCompleted ? null : DateTime.now(),
      clearCompletedAt: wasCompleted,
    );

    // Apply the change immediately; roll it back if the server rejects it.
    _tasks = _tasks
        .map((item) => item.id == task.id ? optimistic : item)
        .toList();
    _error = null;
    _notify();

    try {
      final result = await _repository.toggleComplete(task.id);
      final nowCompleted = result.task.isCompleted;

      _tasks = _tasks
          .map((item) => item.id == task.id ? result.task : item)
          .toList();
      _profile = _withUpdatedStats(
        result.gamification,
        wasCompleted: wasCompleted,
        nowCompleted: nowCompleted,
      );

      if (nowCompleted && !wasCompleted) {
        // Keep the celebration context alive until the mascot has answered.
        _celebrating = true;
        _dialogText = null;
        _notify();
        await Future<void>.delayed(const Duration(milliseconds: 1600));
        await tapMascot();
        _celebrating = false;
        _notify();
      } else {
        _notify();
      }
      return result.gamification;
    } on ApiException catch (error) {
      _tasks = previousTasks;
      if (error.isUnauthorized) await _auth.handleExpiredSession();
      _error = error.message;
      _notify();
      return null;
    } on NetworkException catch (error) {
      _tasks = previousTasks;
      _error = error.message;
      _notify();
      return null;
    }
  }

  UserProfile? _withUpdatedStats(
    GamificationResult gamification, {
    required bool wasCompleted,
    required bool nowCompleted,
  }) {
    final current = _profile;
    if (current == null) return null;

    final delta = wasCompleted == nowCompleted ? 0 : (nowCompleted ? 1 : -1);
    final completedTasks = (current.completedTasks + delta)
        .clamp(0, 1 << 30)
        .toInt();

    return UserProfile(
      id: current.id,
      email: current.email,
      name: current.name,
      pictureUrl: current.pictureUrl,
      currentStreak: gamification.currentStreak,
      lastCompletedDate: nowCompleted
          ? DateTime.now()
          : current.lastCompletedDate,
      totalTasks: current.totalTasks,
      completedTasks: completedTasks,
      completedToday: todayCompleted,
      completionRate: current.totalTasks == 0
          ? 0
          : completedTasks / current.totalTasks,
    );
  }
}
