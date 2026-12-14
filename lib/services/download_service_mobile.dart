import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

Future<void> downloadFile(String url, String fileName) async {
  if (url.trim().isEmpty) return;

  final response = await http.get(Uri.parse(url));
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw HttpException('PDF download failed: ${response.statusCode}');
  }

  final safeName = fileName.replaceAll(RegExp(r'[/\\:*?"<>|]'), '_');
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$safeName');
  await file.writeAsBytes(response.bodyBytes, flush: true);
}
