import 'package:flutter/material.dart';
import '../model/NasFile.dart'; // Note que ajustei para o nome do SEU arquivo

class FileTile extends StatelessWidget {
  final NasFile file;
  final VoidCallback onDelete;
  final VoidCallback onDownload;

  const FileTile({
    Key? key,
    required this.file,
    required this.onDelete,
    required this.onDownload,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: const Icon(Icons.insert_drive_file, color: Colors.blue),
        title: Text(file.name),
        subtitle: Text("${(file.size / 1024).toStringAsFixed(2)} KB"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.download, color: Colors.green),
              onPressed: onDownload,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
