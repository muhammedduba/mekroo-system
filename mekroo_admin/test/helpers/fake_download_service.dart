import 'package:mekroo_admin/app/core/services/download/app_file_download_service.dart';

/// Records every downloaded file instead of touching a browser.
class FakeDownloadService implements AppFileDownloadService {
  final List<({String fileName, String text, String mimeType})> files = [];

  @override
  void downloadText({required String fileName, required String text, String mimeType = 'application/json'}) {
    files.add((fileName: fileName, text: text, mimeType: mimeType));
  }
}
