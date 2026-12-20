
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

class FirestoreTaskRepository implements TaskRepository {
  final FirebaseFirestore firestore;

  FirestoreTaskRepository(this.firestore);

  CollectionReference<Map<String, dynamic>> get _tasks =>
      firestore.collection('tasks');

  @override
  Stream<List<Task>> watchTasks(String userId) {
    return _tasks
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final tasks = snapshot.docs.map((doc) {
        final data = doc.data();

        return Task(
          id: doc.id,
          userId: data['userId'] as String,
          title: data['title'] as String,
          description: data['description'] as String,
          dueDate: (data['dueDate'] as Timestamp).toDate(),
          priority: TaskPriority.values.firstWhere(
            (p) => p.name == data['priority'],
            orElse: () => TaskPriority.medium,
          ),
          isCompleted: data['isCompleted'] as bool,
          createdAt: (data['createdAt'] as Timestamp).toDate(),
          updatedAt: (data['updatedAt'] as Timestamp).toDate(),
        );
      }).toList();

      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return tasks;
    });
  }

  @override
  Future<void> addTask(Task task) async {
    await _tasks.add({
      'userId': task.userId,
      'title': task.title,
      'description': task.description,
      'dueDate': Timestamp.fromDate(task.dueDate),
      'priority': task.priority.name,
      'isCompleted': task.isCompleted,
      'createdAt': Timestamp.fromDate(task.createdAt),
      'updatedAt': Timestamp.fromDate(task.updatedAt),
    });
  }

  @override
  Future<void> updateTask(Task task) async {
    await _tasks.doc(task.id).update({
      'title': task.title,
      'description': task.description,
      'dueDate': Timestamp.fromDate(task.dueDate),
      'priority': task.priority.name,
      'isCompleted': task.isCompleted,
      'updatedAt': Timestamp.fromDate(task.updatedAt),
    });
  }

  @override
  Future<void> deleteTask({
    required String taskId,
    required String userId,
  }) async {
    final doc = await _tasks.doc(taskId).get();

    if (doc.exists && doc.data()?['userId'] == userId) {
      await doc.reference.delete();
    }
  }
}
