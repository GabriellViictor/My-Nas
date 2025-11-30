import 'package:flutter/material.dart';
import 'package:meu_nas_app/pages/server_page.dart';
import 'package:provider/provider.dart';
import '../widgets/FileTile.dart';
import '../bloc/nas_controller.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Carrega os arquivos assim que abre o app
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NasController>(context, listen: false).loadFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NasController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Meu NAS Pessoal"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_remote), // Ícone de admin
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ServerPage()),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.pickAndUploadFiles(),
        label: const Text("Upload"),
        icon: const Icon(Icons.cloud_upload),
      ),

      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : controller.errorMessage != null
          ? Center(child: Text(controller.errorMessage!))
          : RefreshIndicator(
              onRefresh: controller.loadFiles,
              child: ListView.builder(
                itemCount: controller.files.length,
                itemBuilder: (ctx, index) {
                  final file = controller.files[index];
                  return FileTile(
                    file: file,
                    onDelete: () => controller.deleteFile(file.name),
                    onDownload: () {
                      // Lógica de download visual (implementaremos depois se quiser)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Download iniciado...")),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
