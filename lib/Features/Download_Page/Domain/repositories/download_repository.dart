import '../entities/download_platform.dart';

abstract class DownloadRepository {
  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required DownloadPlatform platform,
  });
}
