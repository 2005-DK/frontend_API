import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';

/// Visualiseur du contrat PDF d'un bail, à partir de son URL publique.
class LeaseContractScreen extends StatelessWidget {
  const LeaseContractScreen({super.key, required this.pdfUrl});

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
      appBar: AppBar(title: const Text('Contrat de location')),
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
