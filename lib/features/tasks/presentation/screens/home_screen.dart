import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/task_providers.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../domain/entities/task.dart';
import 'package:intl/intl.dart';
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {  
  String selectedFilter = 'All';
  TaskPriority? selectedPriority;
  String searchQuery = '';
  List<Task> filterTasks(List<Task> tasks) {
  return tasks.where((Task task) {
    if (selectedFilter == 'Pending' && task.isCompleted) return false;
    if (selectedFilter == 'Completed' && !task.isCompleted) return false;

    if (selectedPriority != null &&
        task.priority != selectedPriority) {
      return false;
    }
if (!task.title.toLowerCase().contains(searchQuery.toLowerCase())) {
  return false;
}
    return true;
  }).toList();
}
  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);
    //final user = ref.watch(authStateProvider).value;
final name = ref.watch(userNameProvider).value;
final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gig Task Manager',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: tasksAsync.when(
        data: (tasks) {
          final filteredTasks = filterTasks(tasks);
          final completedTasks =
              tasks.where((task) => task.isCompleted).length;

          final pendingTasks = tasks.length - completedTasks;

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name == null || name.isEmpty ? 'Welcome!' : 'Welcome, $name',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),

                Visibility(
                  child: Row(
                    children: [
                      _buildSummaryCard(
                        'Total Tasks',
                        tasks.length.toString(),
                        Colors.deepPurple,
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        'Pending',
                        pendingTasks.toString(),
                        Colors.orange,
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        'Completed',
                        completedTasks.toString(),
                        Colors.green,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'My Tasks',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),
                Wrap(
  spacing: 8,
  children: [
    ...['All', 'Pending', 'Completed'].map((filter) {
      return ChoiceChip(
        label: Text(filter),
        selected: selectedFilter == filter,
        onSelected: (selected) {
          setState(() {
            selectedFilter = filter;
          });
        },
      );
    }),
  ],
),

const SizedBox(height: 12),

DropdownButtonFormField<TaskPriority?>(
  initialValue: selectedPriority,
  decoration: const InputDecoration(
    labelText: 'Filter by Priority',
    border: OutlineInputBorder(),
  ),
  items: [
    const DropdownMenuItem<TaskPriority?>(
      value: null,
      child: Text('All Priorities'),
    ),
    ...TaskPriority.values.map((priority) {
      return DropdownMenuItem<TaskPriority?>(
        value: priority,
        child: Text(priority.name.toUpperCase()),
      );
    }),
  ],
  onChanged: (value) {
    setState(() {
      selectedPriority = value;
    });
  },
),

                Expanded(
                  child: filteredTasks.isEmpty
                      ? const Center(
                          child: Text(
                            'No tasks found for this filter.',
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];

                            return Card(
                              child: ListTile(
                                leading: Checkbox(
                                  value: task.isCompleted,
                                 onChanged: (value) async {
  if (value == null) return;

  try {
    await ref.read(taskRepositoryProvider).updateTask(
      task.copyWith(
        isCompleted: value,
        updatedAt: DateTime.now(),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not update task: $e')),
    );
  }
},
                                ),
                                title: Text(task.title),
                                subtitle: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  children: [
    Text(task.description),

    const SizedBox(height: 6),

    Row(
      children: [
        const Icon(
          Icons.calendar_today,
          size: 14,
          color: Colors.grey,
        ),
        const SizedBox(width: 6),
        Text(
          'Due: ${DateFormat('dd MMM yyyy').format(task.dueDate)}',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    ),
  ],
),
                               trailing: PopupMenuButton<String>(
  onSelected: (value) async {
    if (value == 'edit') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditTaskScreen(task: task),
        ),
      );
    }

    if (value == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Task?'),
          content: const Text(
            'Are you sure you want to delete this task?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        try {
          await ref.read(taskRepositoryProvider).deleteTask(
            taskId: task.id,
            userId: task.userId,
          );

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task deleted successfully!')),
          );
        } catch (e) {
          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Delete failed: $e')),
          );
        }
      }
    }
  },
  itemBuilder: (context) => const [
    PopupMenuItem(
      value: 'edit',
      child: Text('Edit'),
    ),
    PopupMenuItem(
      value: 'delete',
      child: Text('Delete'),
    ),
  ],
),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Text('Error loading tasks: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
            Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AddTaskScreen(),
    ),
  );
          // Add Task screen will be connected here.
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String count,
    Color color,
  ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 8,
          ),
          child: Column(
            children: [
              Text(
                count,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
