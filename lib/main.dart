import 'package:file_picker/file_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'features/documents/domain/entities/uploaded_document.dart';
import 'features/documents/presentation/providers/document_providers.dart';
import 'features/documents/presentation/screens/document_details_screens.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: DocuManagerApp()));
}

class DocuManagerApp extends StatelessWidget {
  const DocuManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Docu Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3157D5)),
      ),
      home: const DocumentsScreen(),
    );
  }
}

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});
  @override
  _DocumentsScreenState createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  PlatformFile? selectedFile;

  @override
  void initState() {
    super.initState();
    ref.read(documentControllerProvider.notifier).loadDocuments();
  }

  // pickDocument
  Future<void> pickDocument() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        // allowMultiple: false,
        // withData: false,
      );

      if (result == null || result.isEmpty) {
        return;
      }
      setState(() {
        selectedFile = result.first;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Unable to select document: $e")));
    }
  }

  /// formateFile size
  String formatFilesize(int? bytes) {
    if (bytes == null) {
      return '0 B';
    }
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  // get file extension

  String getFileExtension(String fileName) {
    final parts = fileName.split('.');
    if (parts.length < 2) return 'FILE';

    return parts.last.toUpperCase();
  }

  Future<void> uploadSelectedDocument() async {
    final file = selectedFile;
    if (file == null) return;

    await ref.read(documentControllerProvider.notifier).upload(file);

    if (!mounted) return;

    final error = ref.read(documentControllerProvider).errorMessage;

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Upload failed: $error')));
    } else {
      setState(() {
        selectedFile = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document upload successfully!')),
      );
    }
  }

  IconData getFileIcon(String fileName) {
    final extention = getFileExtension(fileName);

    switch (extention) {
      case 'PDF':
        return Icons.picture_as_pdf_rounded;
      case 'JPG':
      case 'JPEG':
      case 'PNG':
        return Icons.image_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color getFileColor(String fileName) {
    final extention = getFileExtension(fileName);

    switch (extention) {
      case 'PDF':
        return Colors.red.shade600;
      case 'JPG':
      case 'JPEG':
      case 'PNG':
        return Colors.blue.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  Future<void> openDocument(UploadedDocument document) async {
    try {
      final result = await OpenFilex.open(document.localPath);

      if(!mounted) return;
      if (result.type != ResultType.done){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'Could not open this document.'
          ),),
        );
      }
    } catch (e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open document: $e')),
      );
    }
  }

  String _searchQuery = '';
  bool _newestFirst = true;

  @override
  Widget build(BuildContext context) {
    final documentState = ref.watch(documentControllerProvider);
    final filteredDocumets = documentState.documents.where((document){
      return document.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    filteredDocumets.sort((a,b){
      return _newestFirst
          ? b.uploadedAt.compareTo(a.uploadedAt)
          : a.uploadedAt.compareTo(b.uploadedAt);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Documents"),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Profile screen coming soon")),
              );
            },
            icon: const CircleAvatar(radius: 16, child: SizedBox(width: 8)),
          ),
        ],
      ),
      floatingActionButton: selectedFile == null
          ? null
          : FloatingActionButton.extended(
              onPressed: documentState.isUploading
                  ? null
                  : uploadSelectedDocument,
              label: Text(
                documentState.isUploading ? 'Uploading... ' : 'Upload document',
              ),
              icon: documentState.isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_rounded),
            ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value){
                        setState((){
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search documents...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: _newestFirst
                        ? 'Newest first'
                        : 'Oldest first',
                    onPressed: (){
                      setState((){
                        _newestFirst = !_newestFirst;
                      });
                    },
                    icon: Icon(
                      _newestFirst
                      ? Icons.arrow_downward
                          : Icons.arrow_upward,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16,),
              Text(
                'Manage your documents',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Select a document to prepare it for upload.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              InkWell(
                onTap: documentState.isUploading ? null : pickDocument,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_upload_outlined, size: 56),
                      const SizedBox(height: 16),
                      const Text(
                        'No document selected',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Choose a PDF or Image from your device.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: documentState.isUploading
                            ? null
                            : pickDocument,
                        label: const Text('Choose Document'),
                        icon: const Icon(Icons.folder_open),
                      ),
                    ],
                  ),
                ),
              ),
              // Selected file card
              if (selectedFile != null) ...[
                const SizedBox(height: 20),
                const Text(
                  'Selected file',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: getFileColor(selectedFile!.name),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          getFileIcon(selectedFile!.name),
                          color: getFileColor(selectedFile!.name),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Text(
                              selectedFile!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${getFileExtension(selectedFile!.name)} - ${formatFilesize(selectedFile!.lengthSync())} bytes',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: documentState.isUploading
                            ? null
                            : () {
                                setState(() {
                                  selectedFile = null;
                                });
                              },
                        tooltip: 'Remove selected file',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
              ],

              // upload progress
              if (documentState.isUploading) ...[
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: documentState.uploadProgress,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 20),
                Text(
                  'Uploading '
                  '${(documentState.uploadProgress * 100).toInt()}%',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              // Documents section heading
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Uploaded Documents',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${documentState.documents.length} files',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // documents list
              Expanded(
                child: documentState.documents.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            documentState.documents.isEmpty
                                ? 'No documents yet. Upload your first document.'
                                : 'No documents match your search.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemBuilder: (context, index) {
                          final document = filteredDocumets[index];
                          return InkWell(
                            //onTap: () => openDocument(document),
                            onTap: (){
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DocumentDetailsScreens(document: document),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: getFileColor(document.name)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      getFileIcon(document.name),
                                      color: getFileColor(document.name),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          document.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formatFilesize(document.size),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove document',
                                    onPressed: () {
                                      ref
                                          .read(
                                            documentControllerProvider.notifier,
                                          )
                                          .removeDocument(document.id);
                                    },
                                    icon: Icon(Icons.delete_outline_rounded),
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemCount: filteredDocumets.length,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
