import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/task.dart';
import '../../data/task_repository.dart';

part 'task_provider.g.dart';

@riverpod
class TaskList extends _$TaskList {
  @override
  FutureOr<List<Task>> build() async {
    return ref.watch(taskRepositoryProvider).getTasks();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(taskRepositoryProvider).getTasks());
  }

  Future<void> addTask(Task task) async {
    // Optimistic UI could be implemented here, but we'll stick to simple reload
    await ref.read(taskRepositoryProvider).createTask(task);
    await refresh();
  }

  Future<void> updateTask(Task task) async {
    await ref.read(taskRepositoryProvider).updateTask(task);
    await refresh();
  }

  Future<void> deleteTask(String id) async {
    await ref.read(taskRepositoryProvider).deleteTask(id);
    await refresh();
  }
}
