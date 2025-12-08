class NasFile {
  final String name;
  final int size;
  final bool isDirectory; // <--- Novo campo

  NasFile({required this.name, required this.size, this.isDirectory = false});

  factory NasFile.fromJson(Map<String, dynamic> json) {
    return NasFile(
      name: json['name'],
      size: json['size'] ?? 0,
      isDirectory: json['isDirectory'] ?? false,
    );
  }
}