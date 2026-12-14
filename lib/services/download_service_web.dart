// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;
import 'package:dio/dio.dart';

Future<void> downloadFile(String url, String fileName) async {
  if (url.trim().isEmpty) return;

  final dio = Dio();
  final response = await dio.get<List<int>>(
    url,
    options: Options(
      responseType: ResponseType.bytes,
      headers: {'Accept': 'application/pdf'},
    ),
  );
  final bytes = response.data;
  if (bytes == null) return;

  final safeName = fileName.replaceAll(RegExp(r'[/\\:*?"<>|]'), '_');
  final blob = html.Blob([bytes]);
  final blobUrl = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: blobUrl)
    ..style.display = 'none'
    ..download = safeName;

  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(blobUrl);
}
