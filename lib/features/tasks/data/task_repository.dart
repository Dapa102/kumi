import '../../../core/config/app_config.dart';
import '../../../core/models/models.dart';
import '../../../core/network/api_client.dart';

class TaskRepository {
  TaskRepository(this._api, {bool? useGraphQl})
    : _useGraphQl = useGraphQl ?? AppConfig.useGraphQl;

  final ApiClient _api;
  final bool _useGraphQl;

  static const _taskFields = '''
    id
    title
    description
    dueTime
    isCompleted
    completedAt
  ''';

  static const _profileFields = '''
    id
    email
    name
    pictureUrl
    currentStreak
    lastCompletedDate
    createdAt
    stats { totalTasks completedTasks completedToday completionRate }
  ''';

  Future<List<TaskItem>> fetchTasks({
    DateTime? date,
    String status = 'all',
  }) async {
    if (_useGraphQl) {
      final data = await _api.graphql(
        '''
        query Tasks(\$date: Date, \$status: TaskStatus!, \$limit: Int!, \$offset: Int!) {
          tasks(date: \$date, status: \$status, limit: \$limit, offset: \$offset) {
            items { $_taskFields }
            total
          }
        }
        ''',
        variables: {
          'date': date?.toIso8601String().split('T').first,
          'status': _statusName(status),
          'limit': 100,
          'offset': 0,
        },
      );
      final items =
          (data['tasks'] as Map<String, dynamic>)['items'] as List<dynamic>;
      return items
          .map(
            (item) => TaskItem.fromJson(_snake(item as Map<String, dynamic>)),
          )
          .toList();
    }

    final query = <String, String>{'status': status, 'limit': '100'};
    if (date != null) {
      final iso = date.toIso8601String().split('T').first;
      query['date'] = iso;
    }

    final response = await _api.get('/api/v1/tasks', query: query);
    final items = (response as Map<String, dynamic>)['items'] as List<dynamic>;
    return items
        .map((item) => TaskItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<TaskItem> createTask({
    required String title,
    String? description,
    required DateTime dueTime,
  }) async {
    if (_useGraphQl) {
      final data = await _api.graphql(
        '''
        mutation CreateTask(\$input: CreateTaskInput!) {
          createTask(input: \$input) { $_taskFields }
        }
        ''',
        variables: {
          'input': {
            'title': title,
            'description': description,
            'dueTime': dueTime.toUtc().toIso8601String(),
          },
        },
      );
      return TaskItem.fromJson(
        _snake(data['createTask'] as Map<String, dynamic>),
      );
    }

    final response = await _api.post(
      '/api/v1/tasks',
      body: {
        'title': title,
        'description': description,
        'due_time': dueTime.toUtc().toIso8601String(),
      },
    );
    return TaskItem.fromJson(response as Map<String, dynamic>);
  }

  Future<TaskItem> updateTask({
    required int id,
    required String title,
    String? description,
    required DateTime dueTime,
  }) async {
    if (_useGraphQl) {
      final data = await _api.graphql(
        '''
        mutation UpdateTask(\$id: Int!, \$input: UpdateTaskInput!) {
          updateTask(id: \$id, input: \$input) { $_taskFields }
        }
        ''',
        variables: {
          'id': id,
          'input': {
            'title': title,
            'description': description,
            'dueTime': dueTime.toUtc().toIso8601String(),
          },
        },
      );
      return TaskItem.fromJson(
        _snake(data['updateTask'] as Map<String, dynamic>),
      );
    }

    final response = await _api.put(
      '/api/v1/tasks/$id',
      body: {
        'title': title,
        'description': description,
        'due_time': dueTime.toUtc().toIso8601String(),
      },
    );
    return TaskItem.fromJson(response as Map<String, dynamic>);
  }

  Future<void> deleteTask(int id) async {
    if (_useGraphQl) {
      await _api.graphql(
        '''
        mutation DeleteTask(\$id: Int!) {
          deleteTask(id: \$id) { success deletedId }
        }
        ''',
        variables: {'id': id},
      );
      return;
    }
    await _api.delete('/api/v1/tasks/$id');
  }

  Future<CompleteTaskResult> toggleComplete(int id) async {
    if (_useGraphQl) {
      final data = await _api.graphql(
        '''
        mutation ToggleTask(\$id: Int!, \$isCompleted: Boolean) {
          toggleTaskComplete(id: \$id, isCompleted: \$isCompleted) {
            task { $_taskFields }
            gamification {
              currentStreak
              streakIncreased
              newAchievements {
                id
                code
                name
                description
                icon
                earnedAt
              }
            }
          }
        }
        ''',
        variables: {'id': id},
      );
      final payload = _snake(
        data['toggleTaskComplete'] as Map<String, dynamic>,
      );
      return CompleteTaskResult.fromJson({
        ...(payload['task'] as Map<String, dynamic>),
        'gamification': payload['gamification'],
      });
    }

    final response = await _api.patch('/api/v1/tasks/$id/complete');
    return CompleteTaskResult.fromJson(response as Map<String, dynamic>);
  }

  Future<UserProfile> fetchProfile() async {
    if (_useGraphQl) {
      final data = await _api.graphql('query Me { me { $_profileFields } }');
      return UserProfile.fromJson(_snake(data['me'] as Map<String, dynamic>));
    }
    final response = await _api.get('/api/v1/user/profile');
    return UserProfile.fromJson(response as Map<String, dynamic>);
  }

  Future<UserProfile> updateName(String name) async {
    if (_useGraphQl) {
      final data = await _api.graphql(
        '''
        mutation UpdateProfile(\$input: UpdateProfileInput!) {
          updateProfile(input: \$input) { $_profileFields }
        }
        ''',
        variables: {
          'input': {'name': name},
        },
      );
      return UserProfile.fromJson(
        _snake(data['updateProfile'] as Map<String, dynamic>),
      );
    }
    final response = await _api.put(
      '/api/v1/user/profile',
      body: {'name': name},
    );
    return UserProfile.fromJson(response as Map<String, dynamic>);
  }

  Future<List<Achievement>> fetchAchievements() async {
    if (_useGraphQl) {
      final data = await _api.graphql('''
        query Achievements {
          achievements {
            items { id code name description icon earned earnedAt }
            total
          }
        }
        ''');
      final items =
          (data['achievements'] as Map<String, dynamic>)['items']
              as List<dynamic>;
      return items
          .map(
            (item) =>
                Achievement.fromJson(_snake(item as Map<String, dynamic>)),
          )
          .toList();
    }
    final response = await _api.get('/api/v1/achievements');
    final items = (response as Map<String, dynamic>)['items'] as List<dynamic>;
    return items
        .map((item) => Achievement.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<KumiDialog> fetchDialog({
    required String context,
    int? excludeId,
  }) async {
    if (_useGraphQl) {
      final data = await _api.graphql(
        '''
        query Dialog(\$context: DialogContext, \$excludeId: Int) {
          kumiDialog(context: \$context, excludeId: \$excludeId) {
            id
            context
            text
          }
        }
        ''',
        variables: {'context': context.toUpperCase(), 'excludeId': excludeId},
      );
      return KumiDialog.fromJson(
        _snake(data['kumiDialog'] as Map<String, dynamic>),
      );
    }
    final response = await _api.get(
      '/api/v1/kumi/dialog',
      query: {
        'context': context,
        if (excludeId != null) 'exclude_id': '$excludeId',
      },
    );
    return KumiDialog.fromJson(response as Map<String, dynamic>);
  }

  String _statusName(String status) {
    switch (status) {
      case 'pending':
        return 'PENDING';
      case 'completed':
        return 'COMPLETED';
      default:
        return 'ALL';
    }
  }

  Map<String, dynamic> _snake(Map<String, dynamic> json) {
    return json.map((key, value) {
      final snakeKey = key.replaceAllMapped(
        RegExp(r'[A-Z]'),
        (match) => '_${match[0]!.toLowerCase()}',
      );
      return MapEntry(snakeKey, _snakeValue(value));
    });
  }

  dynamic _snakeValue(dynamic value) {
    if (value is Map<String, dynamic>) return _snake(value);
    if (value is List) return value.map(_snakeValue).toList();
    return value;
  }
}
