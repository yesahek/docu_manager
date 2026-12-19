import 'package:docu_manager/features/documents/data/datasources/local_document_datasource.dart';
import 'package:docu_manager/features/documents/domain/entities/uploaded_document.dart';
import 'package:docu_manager/features/documents/domain/repositories/document_repository.dart';
import 'package:file_picker_platform_interface/src/platform_file.dart';

import '../datasources/mock_document_datasource.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final LocalDocumentDatasource dataSource;
  DocumentRepositoryImpl(this.dataSource);

  @override
  Future<UploadedDocument> uploadDocument({required PlatformFile file, required void Function(double progress) onProgress}) async {
    return dataSource.upload(file: file, onProgress: onProgress);
  }

  @override
  Future<void> deleteDocument(String documentId) {
    return dataSource.deleteDocument(documentId);
  }

  @override
  Future<List<UploadedDocument>> getDocuments() {
    return dataSource.getDocuments();
  }

  @override
  Future<void> renameDocument({required String documentId, required String newName}) {
    return dataSource.renameDocument(documentId: documentId, newName: newName);
  }
}