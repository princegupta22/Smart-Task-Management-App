import 'dart:async';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TaskItem {
  final String taskId;
  final String userId;
  final String taskName;
  final String priority;
  final String? tag;
  final DateTime? createdAt;

  TaskItem({
    required this.taskId,
    required this.userId,
    required this.taskName,
    required this.priority,
    this.tag,
    this.createdAt,
  });

  factory TaskItem.fromMap(Map<String, dynamic> m) {
    return TaskItem(
      taskId: (m['task_id'] ?? m['id'] ?? '') as String,
      userId: (m['user_id'] ?? '') as String,
      taskName: (m['task_name'] ?? '') as String,
      priority: (m['priority'] ?? '') as String,
      tag: m['tag'] as String?,
      createdAt: m['created_at'] == null
          ? null
          : DateTime.tryParse(m['created_at'].toString()),
    );
  }
}

class TaskController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;

  final RxList<TaskItem> tasks = <TaskItem>[].obs;
  final RxString profileName = ''.obs;
  final RxBool isLoading = false.obs;

  String? _channelName;

  @override
  void onInit() {
    super.onInit();
    fetchProfileName();
    fetchTasks();
  }

  @override
  void onClose() {
    _unsubscribe();
    super.onClose();
  }

  void _unsubscribe() {
    if (_channelName != null) {
      try {
        _supabase.removeAllChannels();
      } catch (_) {}
      _channelName = null;
    }
  }

  Future<void> fetchProfileName() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    try {
      final resp = await _supabase
          .from('profiles')
          .select('name')
          .eq('user_id', user.id)
          .maybeSingle();
      if (resp != null && resp['name'] != null) {
        profileName.value = resp['name'] as String;
      }
    } catch (_) {}
  }

  Future<void> fetchTasks() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    try {
      isLoading.value = true;
      final res =
          await _supabase
                  .from('tasks')
                  .select()
                  .eq('user_id', user.id)
                  .order('created_at', ascending: false)
              as List<dynamic>;

      tasks.value = res
          .map((e) => TaskItem.fromMap(e as Map<String, dynamic>))
          .toList();

      _subscribeRealtime();
    } catch (e) {
      print('fetchTasks error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _subscribeRealtime() {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    _unsubscribe();
    _channelName = 'tasks-${user.id}';

    _supabase
        .channel(_channelName!)
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'tasks',
          callback: (payload, [ref]) {
            try {
              final item = TaskItem.fromMap(payload.newRecord);
              if (item.userId == user.id) {
                final exists = tasks.any((t) => t.taskId == item.taskId);
                if (!exists) tasks.insert(0, item);
              }
            } catch (e) {
              print('Insert realtime error: $e');
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'tasks',
          callback: (payload, [ref]) {
            try {
              final item = TaskItem.fromMap(payload.newRecord);
              if (item.userId == user.id) {
                final idx = tasks.indexWhere((t) => t.taskId == item.taskId);
                if (idx != -1) {
                  tasks[idx] = item;
                  tasks.refresh();
                }
              }
            } catch (e) {
              print('Update realtime error: $e');
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'tasks',
          callback: (payload, [ref]) {
            try {
              final id = payload.oldRecord['task_id'] as String?;
              if (id != null) tasks.removeWhere((t) => t.taskId == id);
            } catch (e) {
              print('Delete realtime error: $e');
            }
          },
        )
        .subscribe();
  }

  Future<bool> addTask({
    required String taskName,
    required String priority,
    String? tag,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    try {
      isLoading.value = true;
      await _supabase.from('tasks').insert({
        'user_id': user.id,
        'task_name': taskName,
        'priority': priority,
        'tag': tag ?? 'assigned',
      });
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add task: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateTask({
    required String taskId,
    String? taskName,
    String? priority,
    String? tag,
  }) async {
    try {
      final Map<String, dynamic> updates = {};
      if (taskName != null) updates['task_name'] = taskName;
      if (priority != null) updates['priority'] = priority;
      if (tag != null) updates['tag'] = tag;
      if (updates.isEmpty) return true;
      await _supabase.from('tasks').update(updates).eq('task_id', taskId);
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update task: $e');
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _supabase.from('tasks').delete().eq('task_id', taskId);
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete task: $e');
      return false;
    }
  }
}
