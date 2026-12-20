import 'app_file_download_service_stub.dart' if (dart.library.js_interop) 'app_file_download_service_web.dart';

/// Saves a text file in the browser's downloads (the original `Blob` + `<a download>` export).
abstract class AppFileDownloadService {
  /// The browser implementation (a stub that throws on the VM).
  factory AppFileDownloadService() => createFileDownloadService();

  void downloadText({required String fileName, required String text, String mimeType});
}
