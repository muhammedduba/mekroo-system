import 'app_file_download_service.dart';

/// Outside a browser (unit tests on the VM) there is nothing to download into.
AppFileDownloadService createFileDownloadService() => _AppFileDownloadServiceStub();

class _AppFileDownloadServiceStub implements AppFileDownloadService {
  @override
  void downloadText({required String fileName, required String text, String mimeType = ''}) {
    throw UnsupportedError('File download is only available in the browser.');
  }
}
