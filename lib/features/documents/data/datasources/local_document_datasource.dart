import 'dart:convert';
import 'dart:io';

import 'package:docu_manager/features/documents/domain/entities/uploaded_document.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import '../models/uploaded_document_model.dart';

class LocalDocumentDatasource {
  static const _metadata = 'saved_documents';

  Future<Directory> _getDocumentsDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();

    final directory = Directory('${appDirectory.path}/documents');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<List<UploadedDocumentModel>> getDocuments() async {
    final preferences = await SharedPreferences.getInstance();
    final jsonString = preferences.getString(_metadata);

    if (jsonString == null) return [];
    final List<dynamic> decoded = jsonDecode(jsonString);

    return decoded.map((item) => UploadedDocumentModel.fromMap(item)).toList();
  }

  Future<void> _saveDocuments(List<UploadedDocumentModel> documents) async {
    final preferences = await SharedPreferences.getInstance();

    final jsonString = jsonEncode(
      documents.map((document) => document.toMap()).toList(),
    );

    await preferences.setString(_metadata, jsonString);
  }

  Future<UploadedDocumentModel> upload({
    required PlatformFile file,
    required void Function(double progress) onProgress,
  }) async {
    final sourcePath = file.path;

    if (sourcePath == null) {
      throw Exception('Could not access the selected file');
    }

    final sourceFile = File(sourcePath);

    if (!await sourceFile.exists()) {
      throw Exception('Selected file no longer exists');
    }

    final directory = await _getDocumentsDirectory();

    final id = DateTime.now().microsecondsSinceEpoch.toString();

    // Avoid using the original filename as the stored filename()
    final extension = file.extension ?? 'file';
    final destinationPath = '${directory.path}/$id.$extension';

    final destinationFile = File(destinationPath);
    final sink = destinationFile.openWrite();

    final totalBytes = await sourceFile.length();
    var copiedBytes = 0;

    try {
      await for (final chunk in sourceFile.openRead()) {
        sink.add(chunk);
        copiedBytes += chunk.length;

        final progress = copiedBytes / totalBytes == 0
            ? 1.0
            : copiedBytes / totalBytes;

        onProgress(progress.clamp(0.0, 1.0));
      }
      await sink.flush();
      await sink.close();
    } catch (_) {
      await sink.close();
      if (await destinationFile.exists()) {
        await destinationFile.delete();
      }
      rethrow;
    }
    final document = UploadedDocumentModel(
      id: id,
      name: file.name,
      size: totalBytes,
      uploadedAt: DateTime.now(),
      localPath: destinationPath,
    );
    final documents = await getDocuments();
    documents.insert(0, document);

    await _saveDocuments(documents);
    return document;
  }

  Future<void> deleteDocument(String id) async {
    final documents = await getDocuments();
    final document = documents.firstWhere((item) => item.id == id);
    final file = File(document.localPath);

    if (await file.exists()) {
      await file.delete();
    }

    documents.removeWhere((item) => item.id == id);
    await _saveDocuments(documents);
  }

  Future<void> renameDocument({
    required String documentId,
    required String newName,
  }) async {
    final documents = await getDocuments();

    final index = documents.indexWhere(
          (document) => document.id == documentId,
    );

    if (index == -1) {
      throw Exception('Document not found.');
    }

    final updatedMap = documents[index].toMap()
      ..['name'] = newName;

    final updatedDocument = UploadedDocumentModel.fromMap(updatedMap);

    documents[index] = updatedDocument;

    await _saveDocuments(documents);
  }
}
