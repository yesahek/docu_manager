class UploadedDocument {
  final String id;
  final String name;
  final int size;
  final DateTime uploadedAt;
  final String localPath;

  const UploadedDocument({
    required this.id,
    required this.name,
    required this.size,
    required this.uploadedAt,
    required this.localPath,
  });
}
