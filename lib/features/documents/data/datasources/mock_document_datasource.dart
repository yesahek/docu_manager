//
// import 'package:docu_manager/features/documents/data/models/uploaded_document_model.dart';
// import 'package:file_picker/file_picker.dart';
//
// class MockDocumentDatasource {
//   Future<UploadedDocumentModel> upload({
//     required PlatformFile file,
//     required void Function(double progress) onProgress,
// }) async {
//     for (int i = 0; i < 100; i++) {
//       await Future.delayed(const Duration(milliseconds: 100));
//       onProgress(i/ 100);
//     }
//     return UploadedDocumentModel(
//       id: DateTime.now().microsecondsSinceEpoch.toString(),
//       name: file.name,
//       size: file.lengthSync() ?? 0,
//       uploadedAt: DateTime.now(),
//     );
//   }
// }