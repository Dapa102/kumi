import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kumi/core/network/api_client.dart';
import 'package:kumi/features/tasks/data/task_repository.dart';

void main() {
  test('fetchTasks uses GraphQL and maps camelCase fields', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'data': {
            'tasks': {
              'items': [
                {
                  'id': 7,
                  'title': 'Revisi Bab 3',
                  'description': null,
                  'dueTime': '2026-10-19T15:00:00Z',
                  'isCompleted': false,
                  'completedAt': null,
                },
              ],
              'total': 1,
            },
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final repository = TaskRepository(
      ApiClient(client: client, baseUrl: 'http://test'),
      useGraphQl: true,
    );
    final tasks = await repository.fetchTasks(
      date: DateTime(2026, 10, 19),
      status: 'pending',
    );

    expect(captured.url.path, '/graphql');
    expect(captured.method, 'POST');
    expect(captured.headers['X-Timezone-Offset'], isNotNull);
    final body = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(body['query'], contains('query Tasks'));
    expect(body['variables']['status'], 'PENDING');
    expect(tasks.single.id, 7);
    expect(tasks.single.title, 'Revisi Bab 3');
    expect(tasks.single.isCompleted, isFalse);
  });

  test('fetchTasks falls back to REST when GraphQL is disabled', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'items': [
            {
              'id': 9,
              'title': 'REST fallback',
              'description': null,
              'due_time': '2026-10-19T15:00:00Z',
              'is_completed': false,
              'completed_at': null,
              'created_at': '2026-10-18T08:00:00Z',
              'updated_at': '2026-10-18T08:00:00Z',
            },
          ],
          'total': 1,
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final repository = TaskRepository(
      ApiClient(client: client, baseUrl: 'http://test'),
      useGraphQl: false,
    );
    final tasks = await repository.fetchTasks(
      date: DateTime(2026, 10, 19),
      status: 'pending',
    );

    expect(captured.url.path, '/api/v1/tasks');
    expect(captured.url.queryParameters['status'], 'pending');
    expect(captured.url.queryParameters['date'], '2026-10-19');
    expect(tasks.single.id, 9);
    expect(tasks.single.title, 'REST fallback');
  });

  test('toggleComplete maps GraphQL gamification payload', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': {
            'toggleTaskComplete': {
              'task': {
                'id': 7,
                'title': 'Revisi Bab 3',
                'description': null,
                'dueTime': '2026-10-19T15:00:00Z',
                'isCompleted': true,
                'completedAt': '2026-10-19T08:40:00Z',
              },
              'gamification': {
                'currentStreak': 4,
                'streakIncreased': true,
                'newAchievements': [
                  {
                    'id': 1,
                    'code': 'first_steps',
                    'name': 'Langkah Pertama',
                    'description': 'Selesaikan tugas pertamamu',
                    'icon': 'badge_first',
                    'earnedAt': '2026-10-19T08:40:00Z',
                  },
                ],
              },
            },
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final repository = TaskRepository(
      ApiClient(client: client, baseUrl: 'http://test'),
      useGraphQl: true,
    );
    final result = await repository.toggleComplete(7);

    expect(result.task.isCompleted, isTrue);
    expect(result.gamification.currentStreak, 4);
    expect(result.gamification.newAchievements.single.code, 'first_steps');
  });

  test('GraphQL errors become ApiException with code and fields', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'errors': [
            {
              'message': 'Data tidak valid.',
              'extensions': {
                'code': 'VALIDATION_ERROR',
                'fields': {'title': 'Judul wajib diisi'},
              },
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final repository = TaskRepository(
      ApiClient(client: client, baseUrl: 'http://test'),
      useGraphQl: true,
    );

    await expectLater(
      repository.createTask(
        title: '',
        dueTime: DateTime.now().add(const Duration(days: 1)),
      ),
      throwsA(
        isA<ApiException>()
            .having((error) => error.code, 'code', 'VALIDATION_ERROR')
            .having(
              (error) => error.fields?['title'],
              'title field',
              'Judul wajib diisi',
            ),
      ),
    );
  });
}
