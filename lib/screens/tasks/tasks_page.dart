import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lavarnesite/models/task_model.dart';
import 'package:lavarnesite/models/project.dart';
import 'package:lavarnesite/screens/tasks/kanban_column.dart';
import 'package:lavarnesite/screens/tasks/create_task_page.dart';

class TasksPage extends StatefulWidget {
  @override
  _TasksPageState createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String? _selectedProjectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Görevler'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {
              // Show filter dialog
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Project Selector
          Padding(
            padding: EdgeInsets.all(16),
            child: StreamBuilder<QuerySnapshot>(
              stream: _getUserProjectsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return SizedBox();

                List<Project> projects = snapshot.data!.docs
                    .map((doc) => Project.fromFirestore(
                          doc.data() as Map<String, dynamic>,
                          doc.id,
                        ))
                    .toList();

                if (projects.isEmpty) {
                   return Text("Henüz bir proje yok.", style: TextStyle(color: Colors.grey));
                }

                // Auto select first project if none selected
                if (_selectedProjectId == null && projects.isNotEmpty) {
                    // Use addPostFrameCallback or just set it in build but be careful about setState during build.
                    // Better to just use projects[0].id for display if _selectedProjectId is null, or let user pick.
                    // For now, let's force user to pick or auto-pick.
                    _selectedProjectId = projects.first.id;
                }

                return DropdownButton<String>(
                  value: _selectedProjectId,
                  hint: Text('Proje Seçin', style: TextStyle(color: Colors.grey)),
                  isExpanded: true,
                  dropdownColor: Colors.grey[900],
                  style: TextStyle(color: Colors.white),
                  items: projects.map((project) {
                    return DropdownMenuItem(
                      value: project.id,
                      child: Text(project.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedProjectId = value);
                  },
                );
              },
            ),
          ),

          // Kanban Board
          if (_selectedProjectId != null)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('projects')
                    .doc(_selectedProjectId)
                    .collection('tasks')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                     return Center(child: Text("Hata: ${snapshot.error}", style: TextStyle(color: Colors.red)));
                  }
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  List<Task> tasks = snapshot.data!.docs
                      .map((doc) => Task.fromFirestore(
                            doc.data() as Map<String, dynamic>,
                            doc.id,
                          ))
                      .toList();

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: TaskStatus.values.map((status) {
                        List<Task> statusTasks = tasks.where((t) => t.status == status).toList();
                        return KanbanColumn(
                          status: status,
                          tasks: statusTasks,
                          projectId: _selectedProjectId!,
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: _selectedProjectId != null
          ? FloatingActionButton(
              child: Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateTaskPage(projectId: _selectedProjectId!),
                  ),
                );
              },
            )
          : null,
    );
  }

  Stream<QuerySnapshot> _getUserProjectsStream() {
    // Ideally filter by membership.
    return FirebaseFirestore.instance.collection('projects').snapshots();
  }
}
