import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'document_dependencies.dart';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/uploaded_document.dart';

class DocumentState {
  final List<UploadedDocument> documents;
  final bool isUploading;
  final bool isLoading;
  final double uploadProgress;
  final String? errorMessage;

  DocumentState({
    this.documents = const [],
    this.isUploading = false,
    this.isLoading = false,
    this.uploadProgress = 0,
    this.errorMessage,
  });

  DocumentState copyWith({
    List<UploadedDocument>? documents,
    bool? isUploading,
    bool? isLoading,
    double? uploadProgress,
    String? errorMessage,
    bool clearError = true,
  }) {
    return DocumentState(
      documents: documents ?? this.documents,
      isUploading: isUploading ?? this.isUploading,
      isLoading: isLoading ?? this.isLoading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}


class DocumentController extends Notifier<DocumentState> {
  @override
  DocumentState build() => DocumentState();

  Future<void> loadDocuments() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );
    try {
     final useCase = ref.read(getDocumentsUseCaseProvider);
     final documents = await useCase();
      state = state.copyWith(
        documents: documents,
        isLoading: false,
      );
    } catch (e){
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> upload(PlatformFile file) async {
    state = state.copyWith(
      isUploading: true,
      uploadProgress: 0,
      clearError: true,
    );
    try{
      final useCase = ref.read(uploadDocumentUseCaseProvider);
      final document = await useCase(file: file, onProgress: ((progress) {
        state = state.copyWith(
          uploadProgress: progress,
        );
      }));
      state = state.copyWith(
        documents: [...state.documents, document],
        isUploading: false,
        uploadProgress: 0,
        );
      } catch (e) {
      state = state.copyWith(
        isUploading: false,
        uploadProgress: 0,
        errorMessage: e.toString(),
      );
    }
  }

  void removeDocument(String documentId){
    state = state.copyWith(
      documents: state.documents.where((document)=> document.id != documentId).toList(),
    );
  }

  Future<void> deleteDocument(String documentId) async {
    try {
      final useCase = ref.read(deleteDocumentUseCaseProvider);
      final document = await useCase;
      state = state.copyWith(
        documents: state.documents.where((document)=> document.id != documentId).toList(),
      );
    } catch (e){
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> renameDocument({
    required String documentId,
    required String newName,
  }) async {
    try {
      final renameDocument = ref.read(
        renameDocumentUseCaseProvider,
      );

      await renameDocument(documentId,newName
      );

      final updatedDocuments = state.documents.map((document) {
        if (document.id != documentId) {
          return document;
        }

        return UploadedDocument(
          id: document.id,
          name: newName,
          size: document.size,
          uploadedAt: document.uploadedAt,
          localPath: document.localPath,
        );
      }).toList();

      state = state.copyWith(
        documents: updatedDocuments,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Could not rename document: $e',
      );
    }
  }
}