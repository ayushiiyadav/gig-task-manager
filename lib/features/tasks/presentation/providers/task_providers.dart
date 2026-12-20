
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/firestore_task_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../domain/entities/task.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return FirestoreTaskRepository(
    ref.watch(firestoreProvider),
  );
});

final tasksProvider = StreamProvider<List<Task>>((ref) {
  final user = ref.watch(authStateProvider).value;

  if (user == null) {
    return const Stream<List<Task>>.empty();
  }

  return ref.watch(taskRepositoryProvider).watchTasks(user.uid);
});