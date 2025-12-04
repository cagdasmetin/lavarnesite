import 'package:flutter/material.dart';
import 'package:lavarnesite/models/task_model.dart';
import 'package:lavarnesite/screens/tasks/task_detail_page.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskDetailPage(task: task),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                task.title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              SizedBox(height: 8),

              // Priority Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getPriorityColor(task.priority),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  task.priority.displayName,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 8),

              // Due Date
              if (task.dueDate != null)
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      '${task.dueDate!.day}.${task.dueDate!.month}.${task.dueDate!.year}',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),

              // Photo Count
              if (task.photoUrls.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.photo, size: 12, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      '${task.photoUrls.length}',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.grey[600]!;
      case TaskPriority.medium:
        return Colors.grey[400]!;
      case TaskPriority.high:
        return Colors.grey[300]!;
      case TaskPriority.critical:
        return Colors.white;
    }
  }
}
