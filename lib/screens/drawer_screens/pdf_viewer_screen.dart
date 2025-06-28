import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class PdfViewerScreen extends StatefulWidget {
  final String filePath;
  final String? title;
  final bool isNetwork;

  const PdfViewerScreen({
    Key? key,
    required this.filePath,
    this.title,
    this.isNetwork = false,
  }) : super(key: key);

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? localPath;
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.isNetwork) {
      _downloadPdf();
    } else {
      localPath = widget.filePath;
    }
  }

  Future<void> _downloadPdf() async {
    setState(() { loading = true; });
    try {
      final response = await http.get(Uri.parse(widget.filePath));
      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/temp_schedule.pdf');
        await file.writeAsBytes(response.bodyBytes);
        setState(() { localPath = file.path; });
      } else {
        setState(() { error = 'Failed to download PDF.'; });
      }
    } catch (e) {
      setState(() { error = 'Error downloading PDF: $e'; });
    } finally {
      setState(() { loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'PDF Viewer'),
      ),
      body: error != null
          ? Center(child: Text(error!))
          : (widget.isNetwork && (localPath == null || loading))
              ? const Center(child: CircularProgressIndicator())
              : PDFView(
                  filePath: localPath,
                  enableSwipe: true,
                  swipeHorizontal: false,
                  autoSpacing: true,
                  pageFling: true,
                  onError: (error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to load PDF: $error')),
                    );
                  },
                  onPageError: (page, error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error on page $page: $error')),
                    );
                  },
                ),
    );
  }
}
