import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/nas_file.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<String> _getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    String ip = prefs.getString('server_ip') ?? 'http://192.168.0.8:3000';
    if (ip.endsWith('/')) ip = ip.substring(0, ip.length - 1);
    return ip;
  }

  // 1. Listar (Aceita path opcional)
  Future<List<NasFile>> getFiles({String path = '/'}) async {
    try {
      final baseUrl = await _getBaseUrl();
      // Envia o path como query parameter
      final response = await _dio.get('$baseUrl/files', queryParameters: {'path': path});
      
      return (response.data as List)
          .map((item) => NasFile.fromJson(item))
          .toList();
    } catch (e) {
      throw Exception('Erro ao carregar arquivos: $e');
    }
  }

  // 2. Criar Pasta (Agora existe!)
  Future<void> createFolder(String folderName, String currentPath) async {
    final baseUrl = await _getBaseUrl();
    await _dio.post('$baseUrl/folders', data: {
      'folderName': folderName,
      'currentPath': currentPath,
    });
  }

  // 3. Mover Arquivos (Agora existe!)
  Future<void> moveFiles(List<String> fileNames, String sourcePath, String destPath) async {
    final baseUrl = await _getBaseUrl();
    await _dio.post('$baseUrl/files/move', data: {
      'files': fileNames,
      'sourcePath': sourcePath,
      'destinationPath': destPath,
    });
  }

  // 4. Upload (Aceita currentPath)
  Future<void> uploadFiles(List<PlatformFile> files, String currentPath) async {
    final baseUrl = await _getBaseUrl();
    FormData formData = FormData();

    for (var file in files) {
      formData.files.add(MapEntry(
        'meusArquivos',
        await MultipartFile.fromFile(file.path!, filename: file.name),
      ));
    }

    await _dio.post('$baseUrl/upload', 
      data: formData, 
      queryParameters: {'path': currentPath}
    );
  }

  // 5. Deletar (Aceita currentPath para saber de onde deletar)
  Future<void> deleteFile(String fileName, String currentPath) async {
    final baseUrl = await _getBaseUrl();
    await _dio.delete('$baseUrl/files/$fileName', 
      queryParameters: {'path': currentPath}
    );
  }
}