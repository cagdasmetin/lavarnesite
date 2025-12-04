import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lavarnesite/models/plan_model.dart';
import 'package:lavarnesite/models/project.dart';
import 'package:lavarnesite/models/task_model.dart';
import 'package:lavarnesite/screens/plans/plan_viewer_page.dart';

class PlansPage extends StatefulWidget {
  @override
  _PlansPageState createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  String? _selectedProjectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Planlar'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
               // Upload plan logic
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Plan yükleme henüz aktif değil.')));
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
              stream: FirebaseFirestore.instance.collection('projects').snapshots(),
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

                if (_selectedProjectId == null && projects.isNotEmpty) {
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

          if (_selectedProjectId != null)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('projects')
                    .doc(_selectedProjectId)
                    .collection('plans')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Center(child: Text("Hata: ${snapshot.error}"));
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

                  List<PlanDrawing> plans = snapshot.data!.docs
                      .map((doc) => PlanDrawing.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
                      .toList();

                  if (plans.isEmpty) {
                      return Center(child: Text("Bu projede plan bulunamadı.", style: TextStyle(color: Colors.grey)));
                  }

                  return ListView.builder(
                    itemCount: plans.length,
                    itemBuilder: (context, index) {
                      final plan = plans[index];
                      return ListTile(
                        leading: Icon(Icons.map, color: Colors.white),
                        title: Text(plan.name, style: TextStyle(color: Colors.white)),
                        subtitle: Text(plan.revision, style: TextStyle(color: Colors.grey)),
                        trailing: Icon(Icons.chevron_right, color: Colors.grey),
                        onTap: () {
                           // Fetch tasks for this plan
                           FirebaseFirestore.instance
                               .collection('projects')
                               .doc(_selectedProjectId)
                               .collection('tasks')
                               .where('planId', isEqualTo: plan.id)
                               .get()
                               .then((taskSnapshot) {
                                   List<Task> tasks = taskSnapshot.docs
                                      .map((doc) => Task.fromFirestore(doc.data(), doc.id))
                                      .toList();

                                   Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => PlanViewerPage(plan: plan, tasks: tasks)),
                                  );
                               });
                        },
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
