import '../entities/download_platform.dart';
import '../repositories/download_repository.dart';

class DownloadFile {
  final DownloadRepository repository;

  const DownloadFile(this.repository);

  Future<void> call({
    required String songFile,
    required String songName,
    required DownloadPlatform platform,
  }) {
    return repository.downloadFile(
      songFile: songFile,
      songName: songName,
      platform: platform,
    );
  }
}
