import 'package:docu_manager/features/documents/domain/entities/uploaded_document.dart';

class UploadedDocumentModel extends UploadedDocument {
  const UploadedDocumentModel({
    required super.id,
    required super.name,
    required super.size,
    required super.uploadedAt,
    required super.localPath,
});
  factory UploadedDocumentModel.fromEntity(UploadedDocument entity){
    return UploadedDocumentModel(
      id: entity.id,
      name: entity.name,
      size: entity.size,
      uploadedAt: entity.uploadedAt,
      localPath: entity.localPath,
    );
  }
  factory UploadedDocumentModel.fromMap(Map<String, dynamic> map){
    return UploadedDocumentModel(
      id: map['id'] as String,
      name: map['name'] as String,
      size: map['size'] as int,
      uploadedAt: DateTime.parse(map['uploaded_at'] as String),
      localPath: map['local_path'] as String,
    );
  }

  Map<String, dynamic> toMap(){
    return {
      'id': id,
      'name': name,
      'size': size,
      'uploaded_at': uploadedAt.toIso8601String(),
      'local_path': localPath,
    };
    }
  }
