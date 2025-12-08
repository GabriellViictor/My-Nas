import 'dart:io';
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_multipart/multipart.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:mime/mime.dart';
import 'package:shelf_multipart/form_data.dart'; // Importante para o Upload

class LocalServer {
  static HttpServer? _server;
  // Caminho base (ajuste se necessário)
  static final String _rootPath = "/storage/emulated/0/Download/MyNas";

  static Future<void> start() async {
    if (_server != null) return;

    final app = Router();

    // 1. STATUS
    app.get('/status', (Request request) {
      return Response.ok(jsonEncode({'status': 'NAS Online'}),
          headers: {'content-type': 'application/json'});
    });

    // 2. LISTAR ARQUIVOS
    app.get('/files', (Request request) {
      final queryPath = request.url.queryParameters['path'] ?? '/';
      if (queryPath.contains('..')) return Response.forbidden('Acesso negado');

      final targetPath = '$_rootPath$queryPath'.replaceAll('//', '/');
      final directory = Directory(targetPath);

      if (!directory.existsSync()) {
        return Response.ok('[]');
      }

      List<Map<String, dynamic>> fileList = [];
      try {
        final entities = directory.listSync();
        for (var entity in entities) {
          final stat = entity.statSync();
          final name = entity.path.split('/').last;
          fileList.add({
            'name': name,
            'size': stat.size,
            'isDirectory': entity is Directory,
            'createdAt': stat.modified.toIso8601String(),
          });
        }
      } catch (e) {
        return Response.internalServerError(body: "Erro: $e");
      }

      // Ordena: Pastas primeiro
      fileList.sort((a, b) {
        if (a['isDirectory'] && !b['isDirectory']) return -1;
        if (!a['isDirectory'] && b['isDirectory']) return 1;
        return 0;
      });

      return Response.ok(jsonEncode(fileList),
          headers: {'content-type': 'application/json'});
    });

    // 3. DOWNLOAD
    app.get('/download/<filename>', (Request request, String filename) {
      final queryPath = request.url.queryParameters['path'] ?? '/';
      if (queryPath.contains('..')) return Response.forbidden('Acesso negado');

      final file = File('$_rootPath$queryPath/$filename'.replaceAll('//', '/'));

      if (!file.existsSync()) {
        return Response.notFound('Arquivo não encontrado');
      }

      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      
      return Response.ok(
        file.openRead(),
        headers: {
          'Content-Type': mimeType,
          'Content-Disposition': 'attachment; filename="$filename"'
        },
      );
    });

    // 4. CRIAR PASTA
    app.post('/folders', (Request request) async {
      try {
        final content = await request.readAsString();
        final map = jsonDecode(content);
        final folderName = map['folderName'];
        final currentPath = map['currentPath'] ?? '/';

        if (currentPath.toString().contains('..')) return Response.forbidden('Acesso negado');

        final fullPath = '$_rootPath$currentPath/$folderName'.replaceAll('//', '/');
        final dir = Directory(fullPath);

        if (await dir.exists()) {
          return Response.badRequest(body: jsonEncode({'error': 'Pasta já existe'}));
        }

        await dir.create(recursive: true);
        return Response.ok(jsonEncode({'message': 'Pasta criada'}));
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': '$e'}));
      }
    });

    // 5. DELETAR
    app.delete('/files/<filename>', (Request request, String filename) async {
       final queryPath = request.url.queryParameters['path'] ?? '/';
       if (queryPath.contains('..')) return Response.forbidden('Acesso negado');

       final fullPath = '$_rootPath$queryPath/$filename'.replaceAll('//', '/');
       final file = File(fullPath);
       final dir = Directory(fullPath);

       try {
         if (await dir.exists()) {
           await dir.delete(recursive: true);
           return Response.ok(jsonEncode({'message': 'Pasta deletada'}));
         } else if (await file.exists()) {
           await file.delete();
           return Response.ok(jsonEncode({'message': 'Arquivo deletado'}));
         } else {
           return Response.notFound(jsonEncode({'error': 'Item não encontrado'}));
         }
       } catch (e) {
         return Response.internalServerError(body: jsonEncode({'error': '$e'}));
       }
    });

    // 6. MOVER ARQUIVOS (Novo!)
    app.post('/files/move', (Request request) async {
      try {
        final content = await request.readAsString();
        final map = jsonDecode(content);
        final List<dynamic> files = map['files'];
        final String sourcePath = map['sourcePath'] ?? '/';
        final String destPath = map['destinationPath'] ?? '/';

        if (sourcePath.contains('..') || destPath.contains('..')) {
          return Response.forbidden('Acesso negado');
        }

        final sourceDir = '$_rootPath$sourcePath'.replaceAll('//', '/');
        final destDir = '$_rootPath$destPath'.replaceAll('//', '/');

        // Garante que destino existe
        if (!await Directory(destDir).exists()) {
          await Directory(destDir).create(recursive: true);
        }

        for (var fileName in files) {
          final file = File('$sourceDir/$fileName');
          final dir = Directory('$sourceDir/$fileName');
          
          if (await file.exists()) {
             await file.rename('$destDir/$fileName');
          } else if (await dir.exists()) {
             await dir.rename('$destDir/$fileName');
          }
        }
        return Response.ok(jsonEncode({'message': 'Arquivos movidos'}));
      } catch (e) {
         return Response.internalServerError(body: jsonEncode({'error': '$e'}));
      }
    });

    // 7. UPLOAD (Novo! Com shelf_multipart)
    app.post('/upload', (Request request) async {
      if (!request.isMultipart) {
        return Response.badRequest(body: 'Não é multipart');
      }

      final queryPath = request.url.queryParameters['path'] ?? '/';
      if (queryPath.contains('..')) return Response.forbidden('Acesso negado');

      final targetDir = Directory('$_rootPath$queryPath'.replaceAll('//', '/'));
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      try {
        // Itera sobre as partes do upload (arquivos)
        await for (final formData in request.multipartFormData) {
          if (formData.part.headers['content-disposition'] == null) continue;
          
          // Pega o nome do arquivo
          final filename = formData.filename; 
          if (filename != null && filename.isNotEmpty) {
             final file = File('${targetDir.path}/$filename');
             // Escreve o stream no arquivo
             await file.openWrite().addStream(formData.part);
          }
        }
        return Response.ok(jsonEncode({'message': 'Upload concluído'}));
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': '$e'}));
      }
    });

    // INICIAR
    try {
      _server = await io.serve(app.call, InternetAddress.anyIPv4, 3000, shared: true);
      print('Servidor Dart rodando em http://${_server!.address.host}:${_server!.port}');
    } catch (e) {
      print("Erro ao iniciar servidor: $e");
    }
  }

  static void stop() {
    _server?.close();
    _server = null;
  }
}