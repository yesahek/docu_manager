
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import '../../domain/entities/uploaded_document.dart';
import '../providers/document_providers.dart';
class DocumentDetailsScreens extends ConsumerWidget {
  final UploadedDocument document;
  const DocumentDetailsScreens({super.key, required this.document});

  String get fileExtension {
    final parts = document.name.split('.');
    return parts.length > 1 ? parts.last.toUpperCase() : 'FILE';
  }

  String get formattedSize {
    if (document.size < 1024){
      return '${document.size} B';
    }

    if (document.size < 1024 * 1024) {
      return '${(document.size / 1024).toStringAsFixed(1)} KB';
    }

    return '${(document.size / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String get formattedDate {
    final date = document.uploadedAt;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> openDocument(BuildContext context) async {
    final result = await OpenFilex.open(document.localPath);

    if (result.type != ResultType.done){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          result.message.isNotEmpty ? result.message : 'Could not open this document.'
        ),)
      );
    }
  }

  Future<void> deleteDocument(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete Document?'),
        content: Text('Are you sure you want to delet "${document.name}"?'
        'This will also remove the file from your device.'),
        actions: [
          TextButton(
            onPressed: ()=> Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed:()=> Navigator.pop(context, true), child: Text('Delete'),),
        ],
      );
    });
    if (confirmed != true || !context.mounted) return;

    await ref.read(documentControllerProvider.notifier).deleteDocument(document.id);

    if (context.mounted){
      Navigator.pop(context);
    }
  }

  Future<void> renameDocument(
      BuildContext context,
      WidgetRef ref,
      ) async {
    final controller = TextEditingController(
      text: document.name,
    );

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Rename document'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Document name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();

                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newName == null || newName.isEmpty || !context.mounted) {
      return;
    }

    await ref.read(documentControllerProvider.notifier).renameDocument(
      documentId: document.id,
      newName: newName,
    );

    if (!context.mounted) return;

    final error = ref.read(documentControllerProvider).errorMessage;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document renamed.')),
    );

    Navigator.pop(context);
  }


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Document details'),
        actions: [
          IconButton(
            tooltip: 'Rename document',
            onPressed: ()=> renameDocument(context,ref),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.insert_drive_file_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            document.name,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8,),
          Text(
           fileExtension,
           style: theme.textTheme.bodyMedium?.copyWith(
             color: theme.colorScheme.onSurfaceVariant,
           ),
           textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28,),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.storage_outlined),
                  title: const Text('File size'),
                  trailing: Text(formattedSize),
                ),
                const Divider(height: 1,),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Date added'),
                  trailing: Text(formattedDate),
                ),
                const Divider(height: 1,),
                ListTile(leading: const Icon(Icons.phone_android_outlined),
                  title: const Text('Storage'),
                  trailing: const Text('This device'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: ()=> openDocument(context),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open document'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: ()=> deleteDocument(context,ref),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete document'),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}