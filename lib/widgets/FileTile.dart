import 'package:flutter/material.dart';
import '../model/nas_file.dart';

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

  // Define o ícone com base na extensão
  IconData _getFileIcon(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'png':
      case 'jpeg':
        return Icons.image;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'mp4':
      case 'mov':
        return Icons.movie;
      case 'mp3':
      case 'wav':
        return Icons.music_note;
      case 'zip':
      case 'rar':
        return Icons.folder_zip;
      default:
        return Icons.insert_drive_file;
    }
  }

  // Define a cor do ícone
  Color _getIconColor(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    if (['jpg', 'png', 'jpeg'].contains(ext)) return Colors.purple;
    if (ext == 'pdf') return Colors.red;
    if (['mp3', 'wav'].contains(ext)) return Colors.orange;
    if (['mp4', 'mov'].contains(ext)) return Colors.blue;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getIconColor(file.name).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(_getFileIcon(file.name), color: _getIconColor(file.name)),
        ),
        title: Text(
          file.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          "${(file.size / 1024).toStringAsFixed(2)} KB",
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.download_rounded, color: Colors.blueAccent),
              onPressed: onDownload,
              tooltip: 'Baixar',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: onDelete,
              tooltip: 'Deletar',
            ),
          ],
        ),
      ),
    );
  }
}