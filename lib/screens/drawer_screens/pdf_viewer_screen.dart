import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:mea_mobile/services/api/api_service.dart';

class PdfViewerScreen extends StatefulWidget {
  final String filePath;
  final String? title;
  final bool isNetwork;
  final int scheduleId;

  const PdfViewerScreen({
    super.key,
    required this.filePath,
    this.title,
    this.isNetwork = false,
    required this.scheduleId,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? localPath;
  bool loading = false;
  String? error;
  PdfController? pdfController;

  @override
  void initState() {
    super.initState();
    if (widget.isNetwork) {
      _downloadPdf();
    } else {
      localPath = widget.filePath;
      _initPdfController();
    }
  }

  Future<void> _downloadPdf() async {
    setState(() {
      loading = true;
    });
    try {
      final response = await http.get(Uri.parse(widget.filePath));
      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/temp_schedule.pdf');
        await file.writeAsBytes(response.bodyBytes);
        setState(() {
          localPath = file.path;
          _initPdfController();
        });
      } else {
        setState(() {
          error = 'Failed to download PDF.';
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error downloading PDF: $e';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  void _initPdfController() {
    if (localPath != null) {
      pdfController = PdfController(document: PdfDocument.openFile(localPath!));
    }
  }

  @override
  void dispose() {
    pdfController?.dispose();
    super.dispose();
  }

  Future<void> _onDeletePressed() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Schedule'),
            content: const Text(
              'Are you sure you want to delete this schedule?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (confirm == true) {
      try {
        final api = ApiService();
        final response = await api.delete(
          '/api/personal-schedules/${widget.scheduleId}',
        );
        if (response['success'] == true) {
          if (mounted) {
            Navigator.of(context).pop(true); // Indicate deletion
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Schedule deleted successfully')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Failed to delete schedule'),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting schedule: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'PDF Viewer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            onPressed: _onDeletePressed,
          ),
        ],
      ),
      body:
          error != null
              ? Center(child: Text(error!))
              : (widget.isNetwork && (localPath == null || loading))
              ? const Center(child: CircularProgressIndicator())
              : pdfController == null
              ? const Center(child: CircularProgressIndicator())
              : PdfView(
                controller: pdfController!,
                scrollDirection: Axis.vertical,
                onDocumentError: (error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to load PDF: $error')),
                  );
                },
                onPageChanged: (page) {
                  // Optional: handle page changes
                },
              ),
    );
  }
}
