import 'package:docu_manager/features/documents/data/repositories/document_repository_impl.dart';
import 'package:docu_manager/features/documents/domain/repositories/document_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:docu_manager/features/documents/data/datasources/local_document_datasource.dart';

import '../../domain/usecases/upload_document.dart';
import 'document_controller.dart';

// datasource
// final mockDocumentDatasourceProvider = Provider<MockDocumentDatasource>((ref){
//   return MockDocumentDatasource();
// });

final localDatasourceProvider = Provider<LocalDocumentDatasource>((ref){
  return LocalDocumentDatasource();
});

// repository
final documentRepositoryProvider = Provider<DocumentRepository>((ref){
  final dataSource = ref.watch(localDatasourceProvider);
  return DocumentRepositoryImpl(dataSource);
});

// Use case
final uploadDocumentUseCaseProvider = Provider<UploadDocument>((ref){
  final repository = ref.watch(documentRepositoryProvider);
  return UploadDocument(repository);
});

// controller
final documentControllerProvider = NotifierProvider<DocumentController, DocumentState>(
  DocumentController.new,
);

