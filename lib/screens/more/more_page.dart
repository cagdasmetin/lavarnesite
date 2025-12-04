import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class MorePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Daha Fazla')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await AuthService().signOut();
          },
          child: Text('Çıkış Yap'),
        ),
      ),
    );
  }
}
