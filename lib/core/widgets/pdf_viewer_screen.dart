import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../network/dio_client.dart';
import '../theme/app_colors.dart';

/// Visualiseur PDF générique à partir d'une URL publique (contrat de
/// bail, quittance de paiement...).
class PdfViewerScreen extends StatelessWidget {
  const PdfViewerScreen({super.key, required this.title, required this.pdfUrl});

  final String title;
  final String pdfUrl;

  Future<Uint8List> _loadBytes(PdfPageFormat format) async {
    final response = await DioClient.instance.dio.get<List<int>>(
      pdfUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      backgroundColor: AppColors.background,
      body: PdfPreview(
        build: _loadBytes,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
      ),
    );
  }
}
