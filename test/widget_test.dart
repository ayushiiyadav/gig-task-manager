import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gig_task_manager/features/authentication/presentation/screens/login_screen.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';

void main() {
  testWidgets('empty login form shows errors', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  test('copyWith changes only the given field', () {
    final now = DateTime(2026, 1, 1);
    final task = Task(
      id: '1',
      userId: 'u1',
      title: 'Test',
      description: '',
      dueDate: now,
      priority: TaskPriority.low,
      isCompleted: false,
      createdAt: now,
      updatedAt: now,
    );

    final updated = task.copyWith(isCompleted: true);

    expect(updated.isCompleted, true);
    expect(updated.title, 'Test');
    expect(updated.id, '1');
  });
}