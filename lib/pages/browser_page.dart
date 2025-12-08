import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/nas_controller.dart';
import '../model/nas_file.dart';

class BrowserPage extends StatefulWidget {
  const BrowserPage({super.key});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  String? serverIp;

  @override
  void initState() {
    super.initState();
    _loadServerIp();
    // Carrega arquivos iniciais
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NasController>().loadFiles();
    });
  }

  _loadServerIp() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      serverIp = prefs.getString('server_ip') ?? 'http://192.168.0.8:3000';
      if (serverIp!.endsWith('/')) serverIp = serverIp!.substring(0, serverIp!.length - 1);
    });
  }

  // === JANELA DE MOVER ARQUIVOS ===
  void _showMoveDialog(BuildContext context) {
    final controller = context.read<NasController>();
    
    // Filtra: só quero ver pastas para mover meus arquivos para dentro
    final subFolders = controller.files.where((f) => f.isDirectory).toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Mover para qual pasta?"),
        content: subFolders.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "Não há subpastas aqui.\nCrie uma pasta primeiro!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              )
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: subFolders.length,
                  itemBuilder: (ctx, i) {
                    final folder = subFolders[i];
                    return ListTile(
                      leading: const Icon(Icons.folder, color: Colors.amber),
                      title: Text(folder.name),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // Chama o controller para mover
                        controller.moveSelectedFiles(folder.name);
                        
                        Navigator.pop(ctx); // Fecha o diálogo
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Movendo para ${folder.name}...")),
                        );
                      },
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancelar"),
          ),
        ],
      ),
    );
  }

  // === JANELA DE CRIAR PASTA ===
  void _showCreateFolderDialog(BuildContext context) {
    final txt = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Nova Pasta"),
        content: TextField(
          controller: txt,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "Nome da pasta",
            prefixIcon: Icon(Icons.create_new_folder),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () {
              context.read<NasController>().createFolder(txt.text);
              Navigator.pop(ctx);
            },
            child: const Text("Criar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NasController>();

    // Intercepta o botão voltar do Android para navegar nas pastas
    return PopScope(
      canPop: controller.currentPath == '/',
      onPopInvoked: (didPop) {
        if (!didPop) controller.goBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: controller.isSelectionMode
              ? Text("${controller.selectedFiles.length} item(s)")
              : Text(controller.currentPath == '/' ? "Meu NAS" : controller.currentPath),
          
          leading: (controller.currentPath != '/' && !controller.isSelectionMode)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => controller.goBack(),
                )
              : null,
          
          actions: controller.isSelectionMode
              ? [
                  // BOTÃO DE MOVER
                  IconButton(
                    icon: const Icon(Icons.drive_file_move),
                    tooltip: "Mover para pasta",
                    onPressed: () => _showMoveDialog(context),
                  ),
                  // BOTÃO DELETAR
                  IconButton(
                    icon: const Icon(Icons.delete),
                    tooltip: "Excluir selecionados",
                    onPressed: () => controller.deleteSelected(),
                  ),
                  // BOTÃO FECHAR SELEÇÃO
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => controller.clearSelection(),
                  ),
                ]
              : [
                  // BOTÃO CRIAR PASTA (Só aparece se não estiver selecionando)
                  IconButton(
                    icon: const Icon(Icons.create_new_folder),
                    tooltip: "Nova Pasta",
                    onPressed: () => _showCreateFolderDialog(context),
                  ),
                ],
        ),
        body: controller.isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => controller.loadFiles(),
                child: controller.files.isEmpty 
                  ? const Center(child: Text("Pasta vazia", style: TextStyle(color: Colors.grey)))
                  : GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, 
                      childAspectRatio: 0.8,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: controller.files.length,
                    itemBuilder: (ctx, i) {
                      final file = controller.files[i];
                      final isSelected = controller.selectedFiles.contains(file);

                      return GestureDetector(
                        onTap: () {
                          if (controller.isSelectionMode) {
                            controller.toggleSelection(file);
                          } else if (file.isDirectory) {
                            controller.enterFolder(file.name);
                          } else {
                            // Futuro: Abrir arquivo
                          }
                        },
                        onLongPress: () => controller.toggleSelection(file),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.blue.withOpacity(0.2) : Colors.white,
                            border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                               BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 4)
                            ],
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: _buildIcon(file),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                child: Text(
                                  file.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ),
        floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.cloud_upload),
          onPressed: () => controller.uploadFiles(),
        ),
      ),
    );
  }

  Widget _buildIcon(NasFile file) {
    if (file.isDirectory) {
      return const Icon(Icons.folder, size: 60, color: Colors.amber);
    }

    final ext = file.name.split('.').last.toLowerCase();
    
    // Tenta mostrar preview se for imagem e tivermos o IP do servidor
    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext) && serverIp != null) {
      // Monta a URL: http://IP:3000/download/foto.jpg?path=/MinhasFotos
      // IMPORTANTE: Adiciona o path para a API saber onde buscar
      final path = context.read<NasController>().currentPath;
      final url = '$serverIp/download/${file.name}?path=$path';
      
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        // Ícone enquanto carrega
        placeholder: (context, url) => Container(color: Colors.grey[200]),
        // Ícone se der erro (ex: servidor desligado)
        errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, color: Colors.grey),
      );
    }

    IconData icon;
    Color color;
    switch (ext) {
      case 'pdf': icon = Icons.picture_as_pdf; color = Colors.red; break;
      case 'mp3': icon = Icons.music_note; color = Colors.purple; break;
      case 'mp4': icon = Icons.movie; color = Colors.blue; break;
      case 'zip': icon = Icons.folder_zip; color = Colors.orange; break;
      case 'txt': icon = Icons.description; color = Colors.blueGrey; break;
      default: icon = Icons.insert_drive_file; color = Colors.grey;
    }
    return Icon(icon, size: 50, color: color);
  }
}