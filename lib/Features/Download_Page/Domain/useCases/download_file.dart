import 'package:flutter/foundation.dart';
import 'package:ritim/Features/Download_Page/Domain/repositories/download_repository.dart';

class DownloadFile {
  final DownloadRepository repository;

  DownloadFile(this.repository);

  Future<void> call({
    required String songFile,
    required String songName,
    required TargetPlatform platform,
  }) {
    return repository.downloadFile(
      songFile: songFile,
      songName: songName,
      platform: platform,
    );
  }
}
