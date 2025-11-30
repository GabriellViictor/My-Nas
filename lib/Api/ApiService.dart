import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../utils/constants.dart';
import '../model/nas_file.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: Constants.baseUrl));

  // Listar Arquivos
  Future<List<NasFile>> getFiles() async {
    try {
      final response = await _dio.get('/files');
      return (response.data as List)
          .map((item) => NasFile.fromJson(item))
          .toList();
    } catch (e) {
      throw Exception('Erro ao buscar arquivos: $e');
    }
  }

  // Upload
  Future<void> uploadFiles(List<PlatformFile> files) async {
    // Prepara o formulário Multipart
    FormData formData = FormData();

    for (var file in files) {
      formData.files.add(
        MapEntry(
          'meusArquivos',
          await MultipartFile.fromFile(file.path!, filename: file.name),
        ),
      );
    }

    await _dio.post('/upload', data: formData);
  }

  // Deletar
  Future<void> deleteFile(String fileName) async {
    await _dio.delete('/files/$fileName');
  }

  // URL para Download (usada na interface)
  String getDownloadUrl(String fileName) {
    return '${Constants.baseUrl}/download/$fileName';
  }
}
