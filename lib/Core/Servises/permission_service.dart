import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request storage permission (Android)
  static Future<void> requestStorage() async {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      final status = await Permission.storage.status;

      // If denied → request again
      if (status.isDenied) {
        await Permission.storage.request();
      }

      // If permanently denied → open settings (optional)
      if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
    }
  }
}
