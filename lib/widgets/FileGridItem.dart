// widgets/file_grid_item.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:meu_nas_app/model/nas_file.dart';
import '../utils/constants.dart'; // Onde tem a URL base

class FileGridItem extends StatelessWidget {
  final NasFile file;
  final VoidCallback onTap;

  const FileGridItem({super.key, required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Verifica se é imagem pelas extensões comuns
    bool isImage =
        file.name.toLowerCase().endsWith('.jpg') ||
        file.name.toLowerCase().endsWith('.png') ||
        file.name.toLowerCase().endsWith('.jpeg');

    // URL para baixar a imagem (Preview)
    // Supondo que seu server tenha rota estática ou use o endpoint de download
    final imageUrl = '${Constants.baseUrl}/download/${file.name}';

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: isImage
            ? CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(color: Colors.grey[300]),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.broken_image),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.insert_drive_file,
                    size: 40,
                    color: Colors.blue,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
