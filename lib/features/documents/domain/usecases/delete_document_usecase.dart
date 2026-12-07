import 'package:docu_manager/features/documents/domain/repositories/document_repository.dart';

class DeleteDocumentUsecase {
  final DocumentRepository repository;
  DeleteDocumentUsecase(this.repository);

  Future<void> call(String id){
    return repository.deleteDocument(id);
  }
}