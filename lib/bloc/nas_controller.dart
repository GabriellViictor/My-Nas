import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../api/ApiService.dart';
import '../model/nas_file.dart';

class NasController extends ChangeNotifier {
  final ApiService _service = ApiService();

  List<NasFile> files = [];
  bool isLoading = false;
  String? errorMessage;
  
  // Controle de Navegação
  String currentPath = '/';
  
  // Controle de Seleção
  List<NasFile> selectedFiles = [];
  bool get isSelectionMode => selectedFiles.isNotEmpty;

  // Carregar arquivos
  Future<void> loadFiles({String? path}) async {
    if (path != null) currentPath = path;
    
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      files = await _service.getFiles(path: currentPath);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Navegar para pasta
  void enterFolder(String folderName) {
    String newPath = (currentPath == '/') 
        ? '/$folderName' 
        : '$currentPath/$folderName';
    loadFiles(path: newPath);
  }

  // Voltar
  bool goBack() {
    if (currentPath == '/') return false;
    
    List<String> parts = currentPath.split('/');
    parts.removeLast();
    String newPath = parts.join('/');
    if (newPath.isEmpty) newPath = '/';
    
    loadFiles(path: newPath);
    return true;
  }

  // Criar Pasta
  Future<void> createFolder(String name) async {
    try {
      await _service.createFolder(name, currentPath);
      loadFiles();
    } catch (e) {
      errorMessage = "Erro ao criar pasta: $e";
      notifyListeners();
    }
  }

  // Upload
  Future<void> uploadFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      isLoading = true;
      notifyListeners();
      try {
        await _service.uploadFiles(result.files, currentPath);
        await loadFiles();
      } catch (e) {
        errorMessage = "Erro no upload: $e";
      } finally {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  // Mover Arquivos
  Future<void> moveSelectedFiles(String destinationFolder) async {
    try {
      List<String> names = selectedFiles.map((f) => f.name).toList();
      String destPath = (currentPath == '/') 
          ? '/$destinationFolder' 
          : '$currentPath/$destinationFolder';
          
      await _service.moveFiles(names, currentPath, destPath);
      clearSelection();
      loadFiles();
    } catch (e) {
      errorMessage = "Erro ao mover: $e";
      notifyListeners();
    }
  }

  // === MÉTODOS DE DELETAR ===

  // 1. Deletar UM arquivo específico
  Future<void> deleteFile(String fileName) async {
    try {
      // CORREÇÃO: Passando o currentPath junto!
      await _service.deleteFile(fileName, currentPath);
      
      files.removeWhere((element) => element.name == fileName);
      notifyListeners();
    } catch (e) {
      errorMessage = "Erro ao deletar: $e";
      notifyListeners();
    }
  }

  // 2. Deletar VÁRIOS
  Future<void> deleteSelected() async {
    try {
      for (var file in selectedFiles) {
        // CORREÇÃO: Passando o currentPath junto!
        await _service.deleteFile(file.name, currentPath);
      }
      clearSelection();
      loadFiles();
    } catch (e) {
      errorMessage = "Erro ao deletar seleção: $e";
      notifyListeners();
    }
  }

  // Seleção
  void toggleSelection(NasFile file) {
    if (selectedFiles.contains(file)) {
      selectedFiles.remove(file);
    } else {
      selectedFiles.add(file);
    }
    notifyListeners();
  }

  void clearSelection() {
    selectedFiles.clear();
    notifyListeners();
  }
}