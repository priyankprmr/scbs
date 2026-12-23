import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:whatsapp_share_plus/whatsapp_share_plus.dart';

import '../core/utils/currency_formatter.dart';

class WhatsAppShareFailure implements Exception {
  final String message;

  WhatsAppShareFailure(this.message);

  @override
  String toString() => message;
}

class WhatsAppShareService {
  Future<void> shareBillPdf({
    required Uint8List pdfBytes,
    required String invoiceNo,
    required String customerPhone,
    required double total,
  }) async {
    try {
      final directory = await getTemporaryDirectory();
      final safeInvoiceNo = invoiceNo.replaceAll(RegExp(r'[^\w\-]'), '_');
      final fileName = 'invoice-$safeInvoiceNo.pdf';
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(pdfBytes, flush: true);

      await WhatsAppShare.share(
        target: WhatsAppTarget.business,
        text:
            'Invoice $invoiceNo from Shivam Air Cooler — Total: ${formatCurrency(total)}',
        files: [
          ShareFile.fromPath(
            file.path,
            mimeType: 'application/pdf',
            name: fileName,
          ),
        ],
        phone: _normalizePhone(customerPhone),
      );
    } on WhatsAppShareException catch (e) {
      throw WhatsAppShareFailure(_messageFor(e));
    } on FileSystemException catch (e) {
      throw WhatsAppShareFailure(
        'Could not prepare the PDF file: ${e.message}',
      );
    }
  }

  String _normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (digits.length == 11 && digits.startsWith('0')) {
      return '91${digits.substring(1)}';
    }
    if (digits.length == 10) return '91$digits';
    if (digits.length == 13 && digits.startsWith('091')) {
      return digits.substring(1);
    }
    return digits;
  }

  String _messageFor(WhatsAppShareException error) {
    if (error is WhatsAppNotInstalledException) {
      return 'WhatsApp is not installed on this device.';
    }
    if (error is InvalidShareArgumentException) {
      return 'Enter a valid customer phone number with country code.';
    }
    if (error is ShareFileException) {
      return 'Could not prepare the PDF file for WhatsApp.';
    }
    return error.message;
  }
}
