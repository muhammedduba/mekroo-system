import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'app_file_download_service.dart';

AppFileDownloadService createFileDownloadService() => _AppFileDownloadServiceWeb();

/// `exportData` of page.tsx: Blob → object URL → `<a download>` click → revoke.
class _AppFileDownloadServiceWeb implements AppFileDownloadService {
  static const String _jsonMimeType = 'application/json';

  @override
  void downloadText({required String fileName, required String text, String mimeType = _jsonMimeType}) {
    final blob = web.Blob([text.toJS].toJS, web.BlobPropertyBag(type: mimeType));
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    anchor.click();
    web.URL.revokeObjectURL(url);
  }
}
