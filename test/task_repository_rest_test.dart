import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kumi/core/network/api_client.dart';
import 'package:kumi/features/tasks/data/task_repository.dart';

Map<String, dynamic> taskJson({
  int id = 1,
  String title = 'Revisi Bab 3',
  bool isCompleted = false,
}) {
  return {
    'id': id,
    'title': title,
    'description': 'Bab 3 dan 4',
    'due_time': '2026-12-14T09:00:00Z',
    'is_completed': isCompleted,
    'completed_at': isCompleted ? '2026-12-14T10:00:00Z' : null,
  };
}

http.Response jsonResponse(Object body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}

TaskRepository restRepository(MockClient client) {
  return TaskRepository(
    ApiClient(client: client, baseUrl: 'http://test'),
    useGraphQl: false,
  );
}

void main() {
  test('fetchTasks REST sends filters and parses snake_case payload', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return jsonResponse({
        'items': [taskJson()],
        'total': 1,
      });
    });

    final tasks = await restRepository(client)
        .fetchTasks(date: DateTime(2026, 12, 14), status: 'pending');

    expect(captured.method, 'GET');
    expect(captured.url.path, '/api/v1/tasks');
    expect(captured.url.queryParameters['status'], 'pending');
    expect(captured.url.queryParameters['date'], '2026-12-14');
    expect(captured.url.queryParameters['limit'], '100');
    expect(tasks, hasLength(1));
    expect(tasks.single.id, 1);
    expect(tasks.single.title, 'Revisi Bab 3');
    expect(tasks.single.description, 'Bab 3 dan 4');
    expect(tasks.single.isCompleted, isFalse);
  });

  test('fetchTasks REST omits date when not provided', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return jsonResponse({'items': <dynamic>[], 'total': 0});
    });

    final tasks = await restRepository(client).fetchTasks();

    expect(captured.url.queryParameters.containsKey('date'), isFalse);
    expect(captured.url.queryParameters['status'], 'all');
    expect(tasks, isEmpty);
  });

  test('createTask REST posts snake_case due_time and parses result', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return jsonResponse(taskJson(id: 12), 201);
    });

    final created = await restRepository(client).createTask(
      title: 'Revisi Bab 3',
      description: 'Bab 3 dan 4',
      dueTime: DateTime.utc(2026, 12, 14, 9),
    );

    expect(captured.method, 'POST');
    expect(captured.url.path, '/api/v1/tasks');
    final body = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(body['title'], 'Revisi Bab 3');
    expect(body['description'], 'Bab 3 dan 4');
    expect(body['due_time'], '2026-12-14T09:00:00.000Z');
    expect(created.id, 12);
  });

  test('updateTask REST uses PUT on the task id', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return jsonResponse(taskJson(id: 12, title: 'Bab 3 revisi final'));
    });

    final updated = await restRepository(client).updateTask(
      id: 12,
      title: 'Bab 3 revisi final',
      dueTime: DateTime.utc(2026, 12, 15, 9),
    );

    expect(captured.method, 'PUT');
    expect(captured.url.path, '/api/v1/tasks/12');
    expect(updated.title, 'Bab 3 revisi final');
  });

  test('deleteTask REST sends DELETE and accepts 204', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response('', 204);
    });

    await restRepository(client).deleteTask(12);

    expect(captured.method, 'DELETE');
    expect(captured.url.path, '/api/v1/tasks/12');
  });

  test('toggleComplete REST maps task and gamification payload', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return jsonResponse({
        ...taskJson(id: 3, isCompleted: true),
        'gamification': {
          'current_streak': 4,
          'streak_increased': true,
          'new_achievements': [
            {
              'id': 2,
              'code': 'streak_3',
              'name': 'Tiga Hari Berturut',
              'description': 'Streak 3 hari',
              'icon': 'badge_fire3',
              'earned_at': '2026-12-14T10:00:00Z',
            },
          ],
        },
      });
    });

    final result = await restRepository(client).toggleComplete(3);

    expect(captured.method, 'PATCH');
    expect(captured.url.path, '/api/v1/tasks/3/complete');
    expect(result.task.isCompleted, isTrue);
    expect(result.gamification.currentStreak, 4);
    expect(result.gamification.streakIncreased, isTrue);
    expect(result.gamification.newAchievements.single.code, 'streak_3');
    expect(result.gamification.newAchievements.single.earned, isTrue);
  });

  test('fetchProfile REST maps nested stats', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/user/profile');
      return jsonResponse({
        'id': 7,
        'email': 'rani@example.com',
        'name': 'Rani',
        'picture_url': null,
        'current_streak': 4,
        'last_completed_date': '2026-12-14',
        'stats': {
          'total_tasks': 10,
          'completed_tasks': 8,
          'completed_today': 1,
          'completion_rate': 80.0,
        },
      });
    });

    final profile = await restRepository(client).fetchProfile();

    expect(profile.name, 'Rani');
    expect(profile.currentStreak, 4);
    expect(profile.totalTasks, 10);
    expect(profile.completedTasks, 8);
    expect(profile.completionRate, 80.0);
  });

  test('REST error detail becomes ApiException with code and fields', () async {
    final client = MockClient((request) async {
      return jsonResponse({
        'detail': {
          'code': 'VALIDATION_ERROR',
          'message': 'Data tidak valid.',
          'fields': {'title': 'Judul wajib diisi'},
        },
      }, 422);
    });

    await expectLater(
      restRepository(client)
          .createTask(title: '', dueTime: DateTime.utc(2026, 12, 14, 9)),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having((e) => e.code, 'code', 'VALIDATION_ERROR')
            .having(
              (e) => e.fields?['title'],
              'fields.title',
              'Judul wajib diisi',
            ),
      ),
    );
  });

  test('transport failure becomes NetworkException', () async {
    final client = MockClient((request) async {
      throw http.ClientException('Connection refused');
    });

    await expectLater(
      restRepository(client).fetchTasks(),
      throwsA(
        isA<NetworkException>().having(
          (e) => e.message,
          'message',
          contains('Tidak dapat terhubung ke server'),
        ),
      ),
    );
  });
}
