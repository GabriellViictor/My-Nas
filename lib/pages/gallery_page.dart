import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../bloc/nas_controller.dart';
import '../widgets/FileGridItem.dart'; // Certifique-se que o nome do arquivo bate
import 'package:meu_nas_app/model/nas_file.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  @override
  void initState() {
    super.initState();
    // Carrega os arquivos ao entrar na galeria
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NasController>(context, listen: false).loadFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Galeria de Fotos")),
      body: Consumer<NasController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          //  Filtra apenas o que é imagem (jpg, png,jpeg)
          final images = controller.files.where((file) {
            final name = file.name.toLowerCase();
            return name.endsWith('.jpg') ||
                name.endsWith('.png') ||
                name.endsWith('.jpeg');
          }).toList();

          if (images.isEmpty) {
            return const Center(child: Text("Nenhuma imagem encontrada."));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // 3 colunas
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: images.length,
            itemBuilder: (context, index) {
              return FileGridItem(
                file: images[index],
                onTap: () {
                  // Futuramente: Abrir em tela cheia
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Abrir imagem...")),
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
