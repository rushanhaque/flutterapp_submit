import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/task_provider.dart';
import 'package:task_manager/features/auth/presentation/providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: taskState.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.task, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No tasks yet.', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => ref.read(taskListProvider.notifier).refresh(),
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            ).animate().fade().scale();
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(taskListProvider.notifier).refresh(),
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final isCompleted = task.status == 'completed';

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 2,
                  child: ListTile(
                    onTap: () => context.push('/task_form', extra: task),
                    contentPadding: const EdgeInsets.all(16),
                    leading: Checkbox(
                      value: isCompleted,
                      onChanged: (value) {
                         ref.read(taskListProvider.notifier).updateTask(
                           task.copyWith(status: value == true ? 'completed' : 'pending')
                         );
                      },
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(task.description),
                        const SizedBox(height: 8),
                        Text(
                          'Due: ${DateFormat.yMMMd().format(task.dueDate)}',
                          style: TextStyle(
                            color: task.dueDate.isBefore(DateTime.now()) && !isCompleted
                                ? Theme.of(context).colorScheme.error
                                : Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => ref.read(taskListProvider.notifier).deleteTask(task.id),
                    ),
                  ),
                ).animate().fade(duration: 400.ms, delay: (index * 50).ms).slideX(begin: 0.05, duration: 400.ms);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.read(taskListProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/task_form'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
