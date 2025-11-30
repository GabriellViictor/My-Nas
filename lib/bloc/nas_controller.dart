import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../api/ApiService.dart';
import '../model/nas_file.dart';

class NasController extends ChangeNotifier {
  final ApiService _service = ApiService();

  List<NasFile> files = [];
  bool isLoading = false;
  String? errorMessage;

  // Carrega a lista inicial
  Future<void> loadFiles() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners(); // Avisa a tela para mostrar o loading

    try {
      files = await _service.getFiles();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners(); // Avisa a tela para mostrar a lista ou erro
    }
  }

  // Faz o Upload
  Future<void> pickAndUploadFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
    );

    if (result != null) {
      isLoading = true;
      notifyListeners();

      try {
        await _service.uploadFiles(result.files);
        await loadFiles(); // Recarrega a lista após enviar
      } catch (e) {
        errorMessage = "Erro ao enviar: $e";
      } finally {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  // Deleta
  Future<void> deleteFile(String name) async {
    await _service.deleteFile(name);
    files.removeWhere((element) => element.name == name);
    notifyListeners();
  }
}
