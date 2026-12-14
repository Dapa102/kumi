import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumi/core/models/models.dart';
import 'package:kumi/shared/widgets/achievement_tile.dart';
import 'package:kumi/shared/widgets/daily_progress_bar.dart';
import 'package:kumi/shared/widgets/task_card.dart';

void main() {
  testWidgets('TaskCard shows strikethrough when completed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: TaskItem(
              id: 1,
              title: 'Belajar',
              dueTime: DateTime.now().add(const Duration(hours: 2)),
              isCompleted: true,
            ),
            onToggle: () {},
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Belajar'));
    expect(text.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('TaskCard toggle button fires callback', (tester) async {
    var toggled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: TaskItem(
              id: 2,
              title: 'Olahraga',
              dueTime: DateTime.now().add(const Duration(hours: 1)),
              isCompleted: false,
            ),
            onToggle: () => toggled = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Selesai'));
    expect(toggled, isTrue);
  });

  testWidgets('DailyProgressBar shows completed over total', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DailyProgressBar(completed: 2, total: 5)),
      ),
    );

    expect(find.text('2 / 5'), findsOneWidget);
    await tester.pumpAndSettle();
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(0.4, 0.001));
  });

  testWidgets('AchievementTile shows lock when not earned', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AchievementTile(
            achievement: Achievement(
              id: 1,
              code: 'streak_7',
              name: 'Seminggu Konsisten',
              description: 'Streak 7 hari',
              icon: 'badge_fire7',
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
  });

  testWidgets('DailyProgressBar handles an empty day', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DailyProgressBar(completed: 0, total: 0)),
      ),
    );

    expect(find.text('0 / 0'), findsOneWidget);
    expect(find.text('Belum ada tugas hari ini'), findsOneWidget);
    await tester.pumpAndSettle();
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0);
  });

  testWidgets('DailyProgressBar celebrates a completed day', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DailyProgressBar(completed: 3, total: 3)),
      ),
    );

    expect(find.text('3 / 3'), findsOneWidget);
    expect(
      find.text('Semua tugas hari ini selesai. Kerja bagus!'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 1.0);
  });

  testWidgets('AchievementTile shows earned streak icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AchievementTile(
            achievement: Achievement(
              id: 2,
              code: 'streak_7',
              name: 'Seminggu Konsisten',
              description: 'Streak 7 hari',
              icon: 'badge_fire7',
              earned: true,
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
  });

  testWidgets('TaskCard labels the toggle for completed tasks', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: TaskItem(
              id: 3,
              title: 'Sudah selesai',
              dueTime: DateTime.now().subtract(const Duration(hours: 1)),
              isCompleted: true,
            ),
            onToggle: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('Belum selesai'), findsOneWidget);
    expect(find.byTooltip('Selesai'), findsNothing);
    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
  });

  testWidgets('TaskCard marks an overdue pending task', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: TaskItem(
              id: 4,
              title: 'Terlambat',
              dueTime: DateTime.now().subtract(const Duration(hours: 2)),
              isCompleted: false,
            ),
            onToggle: () {},
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(find.byTooltip('Selesai'), findsOneWidget);
  });
}
