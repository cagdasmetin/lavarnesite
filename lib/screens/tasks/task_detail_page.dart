import 'package:flutter/material.dart';
import 'package:lavarnesite/models/task_model.dart';

class TaskDetailPage extends StatelessWidget {
  final Task task;

  TaskDetailPage({required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Görev Detayı'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: Theme.of(context).textTheme.displayMedium),
            SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text(task.priority.displayName),
                  backgroundColor: Colors.grey[800],
                  labelStyle: TextStyle(color: Colors.white),
                ),
                SizedBox(width: 8),
                Chip(
                  label: Text(task.status.displayName),
                  backgroundColor: Colors.grey[800],
                  labelStyle: TextStyle(color: Colors.white),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(task.description, style: Theme.of(context).textTheme.bodyLarge),
            // Photos, Comments, History would go here
          ],
        ),
      ),
    );
  }
}
