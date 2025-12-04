import 'package:flutter/material.dart';
import 'package:lavarnesite/services/auth_service.dart';

class MorePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text('Daha Fazla')),
      body: StreamBuilder(
        stream: AuthService().currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;

          return ListView(
            children: [
              if (user != null)
                UserAccountsDrawerHeader(
                  decoration: BoxDecoration(color: Colors.grey[900]),
                  accountName: Text(user.displayName, style: TextStyle(color: Colors.white, fontSize: 18)),
                  accountEmail: Text(user.email, style: TextStyle(color: Colors.grey)),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.grey,
                    backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                    child: user.photoUrl == null ? Icon(Icons.person, size: 40, color: Colors.white) : null,
                  ),
                ),

              ListTile(
                leading: Icon(Icons.settings, color: Colors.white),
                title: Text('Ayarlar', style: TextStyle(color: Colors.white)),
                onTap: () {
                  // Settings page
                },
              ),

              ListTile(
                leading: Icon(Icons.exit_to_app, color: Colors.red),
                title: Text('Çıkış Yap', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  await AuthService().signOut();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
