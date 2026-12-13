import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'download_notification_service.dart';

class DownloadNotificationServiceImpl implements DownloadNotificationService {
  final FlutterLocalNotificationsPlugin notificationsPlugin;

  DownloadNotificationServiceImpl(this.notificationsPlugin);

  @override
  Future<void> showDownloadComplete() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'download_channel',
      'Downloads',
      channelDescription: 'Notifications for completed downloads',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(
      0,
      'Download Complete',
      'Your file has been downloaded.',
      notificationDetails,
    );
  }
}
