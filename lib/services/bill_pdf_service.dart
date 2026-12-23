import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:screenshot/screenshot.dart';

import '../../presentation/screens/billing/bill_data.dart';
import '../../presentation/screens/billing/bill_document.dart';

class BillPdfService {
  Future<Uint8List> buildBillPdf(BuildContext context, BillData data) async {
    const captureWidth = 800.0;
    final controller = ScreenshotController();
    final printWidget = InheritedTheme.captureAll(
      context,
      MediaQuery(
        data: MediaQuery.of(context),
        child: SizedBox(
          width: captureWidth,
          child: BillPrintDocument(data: data),
        ),
      ),
    );
    final pngBytes = await controller.captureFromLongWidget(
      printWidget,
      context: context,
      pixelRatio: 3.0,
      constraints: const BoxConstraints(
        minWidth: captureWidth,
        maxWidth: captureWidth,
      ),
      delay: const Duration(milliseconds: 100),
    );

    final image = pw.MemoryImage(pngBytes);
    final imageWidth = (image.width ?? 1).toDouble();
    final imageHeight = (image.height ?? 1).toDouble();
    final pageWidth = PdfPageFormat.a4.width;
    final contentHeight = pageWidth * imageHeight / imageWidth;
    final pageHeight = math.max(PdfPageFormat.a4.height, contentHeight);

    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(pageWidth, pageHeight, marginAll: 0),
        build: (_) => pw.Align(
          alignment: pw.Alignment.topCenter,
          child: pw.Image(
            image,
            width: pageWidth,
            height: contentHeight,
            fit: pw.BoxFit.fill,
          ),
        ),
      ),
    );

    return document.save();
  }
}
