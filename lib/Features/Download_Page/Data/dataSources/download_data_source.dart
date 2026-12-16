import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Domain/entities/download_platform.dart';

class DownloadDataSource {
  static const MethodChannel _downloadChannel = MethodChannel(
    'com.example.turkish_music_app/download',
  );

  final Dio dio;

  DownloadDataSource({
    required this.dio,
  });

  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required DownloadPlatform platform,
  }) async {
    final safeFileName = _sanitizeFileName(songName);
    final fileName = '$safeFileName.mp3';

    final temporaryDirectory = await getTemporaryDirectory();
    final temporaryFile = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}'
      '${DateTime.now().microsecondsSinceEpoch}_$fileName',
    );

    try {
      await dio.download(
        songFile,
        temporaryFile.path,
        deleteOnError: true,
      );

      if (platform == DownloadPlatform.android) {
        await _saveAndroidFile(
          sourcePath: temporaryFile.path,
          fileName: fileName,
        );
        return;
      }

      final directory = await getApplicationDocumentsDirectory();
      final downloadDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}Download',
      );

      if (!await downloadDirectory.exists()) {
        await downloadDirectory.create(recursive: true);
      }

      final destination = File(
        '${downloadDirectory.path}${Platform.pathSeparator}$fileName',
      );

      await temporaryFile.copy(destination.path);
    } finally {
      if (await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
    }
  }

  Future<void> _saveAndroidFile({
    required String sourcePath,
    required String fileName,
  }) async {
    final sdkVersion = await _downloadChannel.invokeMethod<int>(
      'getAndroidSdkInt',
    );

    if (sdkVersion == null) {
      throw PlatformException(
        code: 'ANDROID_VERSION_UNAVAILABLE',
        message: 'Could not determine Android SDK version.',
      );
    }

    if (sdkVersion < 29) {
      final permissionStatus = await Permission.storage.request();

      if (!permissionStatus.isGranted) {
        throw PlatformException(
          code: 'STORAGE_PERMISSION_DENIED',
          message: 'Storage permission is required to save the file.',
        );
      }
    }

    await _downloadChannel.invokeMethod<String>(
      'saveToMusic',
      {
        'sourcePath': sourcePath,
        'fileName': fileName,
      },
    );
  }

  String _sanitizeFileName(String fileName) {
    final sanitized = fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .trim()
        .replaceAll(RegExp(r'[. ]+$'), '');

    return sanitized.isEmpty ? 'download' : sanitized;
  }
}
