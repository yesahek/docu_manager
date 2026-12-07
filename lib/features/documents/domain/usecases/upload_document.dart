import 'package:docu_manager/features/documents/domain/entities/uploaded_document.dart';
import 'package:file_picker/file_picker.dart';

import '../repositories/document_repository.dart';

class UploadDocument {
  final DocumentRepository repository;
  UploadDocument(this.repository);

  Future<UploadedDocument> call({
    required PlatformFile file,
    required void Function(double progress) onProgress,
}){
    return repository.uploadDocument(
      file: file,
      onProgress: onProgress,
    );
  }
}