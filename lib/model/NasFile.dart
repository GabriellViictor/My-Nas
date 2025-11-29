class NasFile {
  final String name;
  final int size;
  final String? createdAt;

  NasFile({required this.name, required this.size, this.createdAt});

  // Converte o JSON do servidor para o Objeto Dart
  factory NasFile.fromJson(Map<String, dynamic> json) {
    return NasFile(
      name: json['name'] ?? '',
      size: json['size'] ?? 0,
      createdAt: json['createdAt'],
    );
  }
}
