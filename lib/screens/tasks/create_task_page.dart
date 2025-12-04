import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lavarnesite/models/task_model.dart';

class CreateTaskPage extends StatefulWidget {
  final String projectId;
  final String? planId;
  final double? x;
  final double? y;

  CreateTaskPage({
    required this.projectId,
    this.planId,
    this.x,
    this.y,
  });

  @override
  _CreateTaskPageState createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.open;
  String? _assigneeId;
  DateTime? _dueDate;
  List<String> _photoUrls = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createTask() async {
    if (_titleController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      Task task = Task(
        id: '', // Firestore will generate
        projectId: widget.projectId,
        planId: widget.planId,
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _priority,
        status: _status,
        createdBy: FirebaseAuth.instance.currentUser!.uid,
        assigneeId: _assigneeId,
        createdAt: DateTime.now(),
        dueDate: _dueDate,
        photoUrls: _photoUrls,
        x: widget.x,
        y: widget.y,
      );

      await FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .collection('tasks')
          .add(task.toFirestore());

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Yeni Görev'),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: _isLoading ? null : _createTask,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Başlık',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              style: TextStyle(color: Colors.white),
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Açıklama',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            SizedBox(height: 16),
            // Priority Dropdown
            DropdownButtonFormField<TaskPriority>(
              value: _priority,
              dropdownColor: Colors.grey[900],
              decoration: InputDecoration(labelText: 'Öncelik'),
              style: TextStyle(color: Colors.white),
              items: TaskPriority.values.map((priority) {
                return DropdownMenuItem(
                  value: priority,
                  child: Text(priority.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _priority = value);
              },
            ),
            SizedBox(height: 16),
             // Status Dropdown
            DropdownButtonFormField<TaskStatus>(
              value: _status,
              dropdownColor: Colors.grey[900],
              decoration: InputDecoration(labelText: 'Durum'),
              style: TextStyle(color: Colors.white),
              items: TaskStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
