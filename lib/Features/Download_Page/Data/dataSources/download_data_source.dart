import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class DownloadDataSource {
  final Dio dio;

  DownloadDataSource({Dio? dio}) : dio = dio ?? Dio();

  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required TargetPlatform platform,
  }) async {
    final localPath = await _findLocalPath(platform);

    final savedDirectory = Directory(localPath);

    if (!await savedDirectory.exists()) {
      await savedDirectory.create(recursive: true);
    }

    final filePath = '$localPath${Platform.pathSeparator}$songName.mp3';

    await dio.download(
      songFile,
      filePath,
    );
  }

  Future<String> _findLocalPath(TargetPlatform platform) async {
    if (platform == TargetPlatform.android) {
      return '/sdcard/Music';
    }

    final directory = await getApplicationDocumentsDirectory();

    return '${directory.path}${Platform.pathSeparator}Download';
  }
}
