import 'package:docu_manager/features/documents/domain/repositories/document_repository.dart';

class RenameDocument {
  final DocumentRepository repository;

  RenameDocument(this.repository);

  Future<void> call(String documentId, String newName) async {
    await repository.renameDocument(documentId: documentId, newName: newName);
  }
}
