
import '../entities/task.dart';

abstract class TaskRepository {
  Stream<List<Task>> watchTasks(String userId);

  Future<void> addTask(Task task);

  Future<void> updateTask(Task task);

  Future<void> deleteTask({
    required String taskId,
    required String userId,
  });
}
