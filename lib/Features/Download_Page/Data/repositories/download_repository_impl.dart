import '../../Domain/entities/download_platform.dart';
import '../../Domain/repositories/download_repository.dart';
import '../dataSources/download_data_source.dart';
import '../dataSources/download_notification_service.dart';

class DownloadRepositoryImpl implements DownloadRepository {
  final DownloadDataSource dataSource;
  final DownloadNotificationService notificationService;

  DownloadRepositoryImpl({
    required this.dataSource,
    required this.notificationService,
  });

  @override
  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required DownloadPlatform platform,
  }) async {
    await dataSource.downloadFile(
      songFile: songFile,
      songName: songName,
      platform: platform,
    );

    await notificationService.showDownloadComplete();
  }
}
