import 'package:file_picker/file_picker.dart';

import '../entities/uploaded_document.dart';

abstract class DocumentRepository {
  Future<List<UploadedDocument>> getDocuments();
  Future<UploadedDocument> uploadDocument({
    required PlatformFile file,
    required void Function(double progress) onProgress,
});
  Future<void> deleteDocument(String documentId);

  Future<void> renameDocument({
    required String documentId,
    required String newName,
});
}