import 'package:flutter/material.dart';
import 'projects/projects_page.dart';
import 'documents/documents_page.dart';
import 'tasks/tasks_page.dart';
import 'plans/plans_page.dart';
import 'more/more_page.dart';

class MainShell extends StatefulWidget {
  @override
  _MainShellState createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    ProjectsPage(),
    DocumentsPage(),
    TasksPage(),
    PlansPage(),
    MorePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.folder),
            label: 'Projeler',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Dokümanlar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task),
            label: 'Görevler',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Planlar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.more_horiz),
            label: 'Daha Fazla',
          ),
        ],
      ),
    );
  }
}
