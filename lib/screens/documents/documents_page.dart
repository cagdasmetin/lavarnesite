import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lavarnesite/models/document_model.dart';
import 'package:lavarnesite/screens/documents/document_editor_page.dart';
import 'package:lavarnesite/screens/documents/document_list_item.dart';

class DocumentsPage extends StatefulWidget {
  @override
  _DocumentsPageState createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  bool _showPublic = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Dokümanlar'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DocumentEditorPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Toggle: Public / Private
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _showPublic = true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _showPublic ? Colors.white : Colors.grey[800],
                      foregroundColor: _showPublic ? Colors.black : Colors.white,
                    ),
                    child: Text('Public'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _showPublic = false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_showPublic ? Colors.white : Colors.grey[800],
                      foregroundColor: !_showPublic ? Colors.black : Colors.white,
                    ),
                    child: Text('Benim'),
                  ),
                ),
              ],
            ),
          ),

          // Document List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getDocumentsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                   return Center(child: Text('Bir hata oluştu: ${snapshot.error}', style: TextStyle(color: Colors.red)));
                }

                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                List<DocumentFile> documents = snapshot.data!.docs
                    .map((doc) => DocumentFile.fromFirestore(
                          doc.data() as Map<String, dynamic>,
                          doc.id,
                        ))
                    .toList();

                if (documents.isEmpty) {
                    return Center(child: Text("Hiç doküman bulunamadı.", style: TextStyle(color: Colors.grey)));
                }

                return ListView.builder(
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    return DocumentListItem(
                      document: documents[index],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DocumentEditorPage(document: documents[index]),
                        ),
                      ),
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

  Stream<QuerySnapshot> _getDocumentsStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
        // Should ideally not happen if protected by AuthWrapper
        return Stream.empty();
    }
    String userId = user.uid;

    if (_showPublic) {
      return FirebaseFirestore.instance
          .collection('documents')
          .where('visibility', isEqualTo: 'public')
          .orderBy('lastEditedAt', descending: true)
          .snapshots();
    } else {
      return FirebaseFirestore.instance
          .collection('documents')
          .where('createdBy', isEqualTo: userId)
          .orderBy('lastEditedAt', descending: true)
          .snapshots();
    }
  }
}
