import 'package:flutter/material.dart';

import '../models/task.dart';

class TaskItem extends StatelessWidget {
  const TaskItem({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onToggleFavorite,
  });

  final Task task;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggleComplete(),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(task.category),
        trailing: IconButton(
          onPressed: onToggleFavorite,
          icon: Icon(task.isFavorite ? Icons.star : Icons.star_border),
        ),
      ),
    );
  }
}
