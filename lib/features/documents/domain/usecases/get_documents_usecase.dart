import 'package:docu_manager/features/documents/domain/entities/uploaded_document.dart';
import 'package:docu_manager/features/documents/domain/repositories/document_repository.dart';

class GetDocumentsUsecase {
  final DocumentRepository repository;

  GetDocumentsUsecase(this.repository);

  Future<List<UploadedDocument>> call() {
    return repository.getDocuments();
  }
}
