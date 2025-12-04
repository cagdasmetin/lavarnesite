import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lavarnesite/models/document_model.dart';

class DocumentEditorPage extends StatefulWidget {
  final DocumentFile? document;

  DocumentEditorPage({this.document});

  @override
  _DocumentEditorPageState createState() => _DocumentEditorPageState();
}

class _DocumentEditorPageState extends State<DocumentEditorPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  DocumentVisibility _visibility = DocumentVisibility.public;
  List<String> _imageUrls = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.document != null) {
      _titleController.text = widget.document!.title;
      _contentController.text = widget.document!.content;
      _visibility = widget.document!.visibility;
      _imageUrls = List.from(widget.document!.imageUrls);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() => _isLoading = true);

      try {
        // Upload to Firebase Storage
        String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        String docId = widget.document?.id ?? 'temp_${DateTime.now().millisecondsSinceEpoch}';
        Reference ref = FirebaseStorage.instance
            .ref()
            .child('images/documents/$docId/$fileName');

        await ref.putFile(File(image.path));
        String downloadUrl = await ref.getDownloadURL();

        setState(() {
          _imageUrls.add(downloadUrl);
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Resim yüklenemedi: $e')));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveDocument() async {
    setState(() => _isLoading = true);

    try {
        String userId = FirebaseAuth.instance.currentUser!.uid;
        DateTime now = DateTime.now();

        // Prepare data map
        final docData = {
          'projectId': null,
          'title': _titleController.text,
          'content': _contentController.text,
          'visibility': _visibility.toFirestore(),
          'createdBy': widget.document?.createdBy ?? userId,
          'createdAt': widget.document != null ? Timestamp.fromDate(widget.document!.createdAt) : Timestamp.fromDate(now),
          'lastEditedAt': Timestamp.fromDate(now),
          'imageUrls': _imageUrls,
        };

        if (widget.document == null) {
          await FirebaseFirestore.instance
              .collection('documents')
              .add(docData);
        } else {
          await FirebaseFirestore.instance
              .collection('documents')
              .doc(widget.document!.id)
              .update(docData);
        }

        Navigator.pop(context);
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
        setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.document == null ? 'Yeni Doküman' : 'Düzenle'),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: _isLoading ? null : _saveDocument,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  TextField(
                    controller: _titleController,
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: 'Başlık',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Content
                  TextField(
                    controller: _contentController,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: 'İçerik yazın...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Images
                  if (_imageUrls.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _imageUrls.map((url) {
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                url,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() => _imageUrls.remove(url));
                                },
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.close, color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),

                  SizedBox(height: 16),

                  // Add Image Button
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: Icon(Icons.image, color: Colors.white),
                    label: Text('Resim Ekle', style: TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Visibility Switch
                  Row(
                    children: [
                      Icon(
                        _visibility == DocumentVisibility.public ? Icons.public : Icons.lock,
                        color: Colors.grey,
                      ),
                      SizedBox(width: 8),
                      Text(
                        _visibility == DocumentVisibility.public ? 'Public' : 'Private',
                        style: TextStyle(color: Colors.white),
                      ),
                      Spacer(),
                      Switch(
                        value: _visibility == DocumentVisibility.public,
                        onChanged: (value) {
                          setState(() {
                            _visibility = value ? DocumentVisibility.public : DocumentVisibility.private;
                          });
                        },
                        activeColor: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
