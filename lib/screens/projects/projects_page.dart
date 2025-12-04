import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lavarnesite/models/project.dart';
import 'package:lavarnesite/screens/projects/create_project_page.dart';
import 'package:lavarnesite/utils/permissions.dart';

class ProjectsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Projeler'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CreateProjectPage()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // In a real app, you would filter by user membership.
        // For simplicity, we are listing all projects for now.
        // Ideally: collectionGroup('members').where(userId).get() -> projectIds -> fetch projects
        stream: FirebaseFirestore.instance.collection('projects').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Hata: ${snapshot.error}', style: TextStyle(color: Colors.red)));
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          List<Project> projects = snapshot.data!.docs
              .map((doc) => Project.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
              .toList();

          if (projects.isEmpty) {
            return Center(child: Text('Henüz proje yok.', style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return ListTile(
                title: Text(project.name, style: TextStyle(color: Colors.white)),
                subtitle: Text(project.description, style: TextStyle(color: Colors.grey)),
                trailing: Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () {
                   Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProjectDetailPage(project: project)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class CreateProjectPage extends StatefulWidget {
  @override
  _CreateProjectPageState createState() => _CreateProjectPageState();
}

class _CreateProjectPageState extends State<CreateProjectPage> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _createProject() async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Kullanıcı oturumu açık değil');

      // Create Project Doc
      final projectRef = FirebaseFirestore.instance.collection('projects').doc();
      final projectData = {
        'name': name,
        'description': _descController.text.trim(),
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Add project and member in a batch or transaction
      // But for simplicity, we just add them.
      // Note: Security rules might require member to be added by admin,
      // but creating a project is allowed.

      await projectRef.set(projectData);

      // Add creator as admin
      await projectRef.collection('members').doc(user.uid).set({
        'role': 'admin',
      });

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
      appBar: AppBar(title: Text('Yeni Proje')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: 'Proje Adı'),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: 'Açıklama'),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _createProject,
              child: _isLoading ? CircularProgressIndicator(color: Colors.black) : Text('OLUŞTUR'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectDetailPage extends StatefulWidget {
  final Project project;
  ProjectDetailPage({required this.project});

  @override
  _ProjectDetailPageState createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // For simplicity, assume user is a member. In real app, check membership
      setState(() => _userRole = 'owner'); // Placeholder
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.project.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Genel'),
            Tab(text: 'Üyeler'),
            Tab(text: 'Ayarlar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGeneralTab(),
          _buildMembersTab(),
          _buildSettingsTab(),
        ],
      ),
    );
  }

  Widget _buildGeneralTab() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Proje Bilgileri', style: TextStyle(color: Colors.white, fontSize: 20)),
          SizedBox(height: 16),
          Card(
            color: Colors.grey[800],
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ad: ${widget.project.name}', style: TextStyle(color: Colors.white)),
                  SizedBox(height: 8),
                  Text('Açıklama: ${widget.project.description}', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Oluşturulma: ${widget.project.createdAt.toString()}', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.project.id)
          .collection('members')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        List<QueryDocumentSnapshot> members = snapshot.data!.docs;

        return ListView.builder(
          itemCount: members.length,
          itemBuilder: (context, index) {
            var member = members[index].data() as Map<String, dynamic>;
            String userId = members[index].id;
            String role = member['role'] ?? 'worker';

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData) return ListTile(title: Text('Yükleniyor...'));

                var userData = userSnapshot.data!.data() as Map<String, dynamic>?;
                String displayName = userData?['displayName'] ?? 'Bilinmeyen Kullanıcı';
                String email = userData?['email'] ?? '';

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey,
                    child: Text(displayName[0].toUpperCase()),
                  ),
                  title: Text(displayName, style: TextStyle(color: Colors.white)),
                  subtitle: Text('$email - $role', style: TextStyle(color: Colors.grey)),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSettingsTab() {
    if (_userRole == null) return Center(child: CircularProgressIndicator());

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Proje Ayarları', style: TextStyle(color: Colors.white, fontSize: 20)),
          SizedBox(height: 16),
          if (ProjectPermissions.canEditProject(_userRole!))
            ListTile(
              leading: Icon(Icons.edit, color: Colors.white),
              title: Text('Projeyi Düzenle', style: TextStyle(color: Colors.white)),
              onTap: () {
                // Edit project logic
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Düzenleme özelliği yakında eklenecek')),
                );
              },
            ),
          if (ProjectPermissions.canAddMembers(_userRole!))
            ListTile(
              leading: Icon(Icons.person_add, color: Colors.white),
              title: Text('Üye Ekle', style: TextStyle(color: Colors.white)),
              onTap: () {
              // Add member logic
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Üye ekleme özelliği yakında eklenecek')),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.delete, color: Colors.red),
            title: Text('Projeyi Sil', style: TextStyle(color: Colors.red)),
            onTap: () {
              // Delete project logic
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Silme özelliği yakında eklenecek')),
              );
            },
          ),
        ],
      ),
    );
  }
}