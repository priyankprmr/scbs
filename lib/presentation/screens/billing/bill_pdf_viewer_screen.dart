import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class BillPdfViewerScreen extends StatelessWidget {
  final Uint8List pdfBytes;
  final String title;

  const BillPdfViewerScreen({
    super.key,
    required this.pdfBytes,
    this.title = 'Bill PDF',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PdfPreview(
        build: (_) async => pdfBytes,
        pdfFileName: 'bill.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      ),
    );
  }
}
