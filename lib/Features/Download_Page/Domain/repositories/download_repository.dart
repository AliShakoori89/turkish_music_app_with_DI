import 'package:flutter/foundation.dart';

abstract class DownloadRepository {
  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required TargetPlatform platform,
  });
}
