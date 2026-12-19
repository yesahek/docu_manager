import 'package:docu_manager/features/documents/domain/entities/uploaded_document.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local_document_datasource.dart';
import '../../data/datasources/mock_document_datasource.dart';
import '../../data/repositories/document_repository_impl.dart';
import '../../domain/repositories/document_repository.dart';
import '../../domain/usecases/delete_document_usecase.dart';
import '../../domain/usecases/get_documents_usecase.dart';
import '../../domain/usecases/rename_document.dart';
import '../../domain/usecases/upload_document.dart';

// final mockDocumentDatasourceProvider = Provider<MockDocumentDatasource>((ref){
//   return MockDocumentDatasource();
// });
final localDatasourceProvider = Provider<LocalDocumentDatasource>((ref){
  return LocalDocumentDatasource();
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref){
  return DocumentRepositoryImpl(ref.watch(localDatasourceProvider));
});

final uploadDocumentUseCaseProvider = Provider<UploadDocument>((ref){
  return UploadDocument(ref.watch(documentRepositoryProvider));
});

final getDocumentsUseCaseProvider = Provider<GetDocumentsUsecase>((ref){
  return GetDocumentsUsecase(ref.watch(documentRepositoryProvider));
});

final deleteDocumentUseCaseProvider = Provider<DeleteDocumentUsecase>((ref){
  return DeleteDocumentUsecase(ref.watch(documentRepositoryProvider));
});

final renameDocumentUseCaseProvider = Provider<RenameDocument>((ref){
  return RenameDocument(ref.watch(documentRepositoryProvider));
});
