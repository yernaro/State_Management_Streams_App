import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../services/task_event_service.dart';
import '../widgets/stream_status_card.dart';
import '../widgets/task_input_dialog.dart';
import '../widgets/task_item.dart';
import '../widgets/task_stats_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openAddTaskDialog(BuildContext context) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const TaskInputDialog(),
    );

    if (result != null && context.mounted) {
      context.read<TaskProvider>().addTask(
            result['title'] as String,
            result['category'] as String,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final stream = context.read<TaskEventService>().taskEvents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Flow Manager'),
        actions: [
          IconButton(
            onPressed: provider.toggleTheme,
            icon: Icon(provider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddTaskDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            provider.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: provider.retryLoading,
                            child: const Text('Retry loading'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StreamStatusCard(stream: stream),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            TaskStatsCard(
                              title: 'Pending',
                              value: provider.pendingCount,
                              icon: Icons.pending_actions,
                            ),
                            const SizedBox(width: 12),
                            TaskStatsCard(
                              title: 'Completed',
                              value: provider.completedCount,
                              icon: Icons.check_circle_outline,
                            ),
                            const SizedBox(width: 12),
                            TaskStatsCard(
                              title: 'Favorites',
                              value: provider.favoriteCount,
                              icon: Icons.star_outline,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 8,
                          children: provider.categories.map((category) {
                            return ChoiceChip(
                              label: Text(category),
                              selected: provider.selectedCategory == category,
                              onSelected: (_) => provider.changeCategory(category),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: provider.simulateStreamError,
                                child: const Text('Simulate Stream Error'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: provider.simulateLoadError,
                                child: const Text('Simulate Loading Error'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: provider.filteredTasks.isEmpty
                              ? const Center(
                                  child: Text('No tasks found for this category.'),
                                )
                              : ListView.builder(
                                  itemCount: provider.filteredTasks.length,
                                  itemBuilder: (context, index) {
                                    final task = provider.filteredTasks[index];
                                    return TaskItem(
                                      task: task,
                                      onToggleComplete: () => provider.toggleTaskStatus(task.id),
                                      onToggleFavorite: () => provider.toggleFavorite(task.id),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
