import 'package:flutter/material.dart';
import 'package:lavarnesite/models/document_model.dart';

class DocumentListItem extends StatelessWidget {
  final DocumentFile document;
  final VoidCallback onTap;

  const DocumentListItem({
    Key? key,
    required this.document,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        document.visibility == DocumentVisibility.public
            ? Icons.public
            : Icons.lock,
        color: Colors.grey,
      ),
      title: Text(
        document.title,
        style: TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        'Oluşturan: ${document.createdBy}',
        style: TextStyle(color: Colors.grey),
      ),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
