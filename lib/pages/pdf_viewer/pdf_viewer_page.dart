import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:io';

class PDFViewerPage extends StatefulWidget {
  final String pdfAssetPath;
  final String title;

  const PDFViewerPage({
    super.key,
    required this.pdfAssetPath,
    required this.title,
  });

  @override
  _PDFViewerPageState createState() => _PDFViewerPageState();
}

class _PDFViewerPageState extends State<PDFViewerPage> {
  String? localFilePath;

  @override
  void initState() {
    super.initState();
    _loadPdfFromAssets();
  }

  Future<void> _loadPdfFromAssets() async {
    final file = await _copyAssetToLocal(widget.pdfAssetPath);
    setState(() {
      localFilePath = file.path;
    });
  }

  Future<File> _copyAssetToLocal(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final file = File('${(await getTemporaryDirectory()).path}/temp.pdf');
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 20, // Измените размер шрифта здесь
            fontWeight: FontWeight
                .normal, // Добавьте, если нужно изменить толщину шрифта
          ),
        ),
      ),
      body: localFilePath != null
          ? PDFView(
              filePath: localFilePath,
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
