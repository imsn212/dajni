// lib/helpers/permissions_helper.dart
import 'package:permission_handler/permission_handler.dart';

class PermissionsHelper {
  static Future<void> requestAllPermissions() async {
    await [
      Permission.storage,
      Permission.photos,
      Permission.camera,
      Permission.location,
    ].request();

    // فتح الإعدادات لو بعض الصلاحيات مرفوضة بشكل دائم
    if (await Permission.storage.isPermanentlyDenied ||
        await Permission.photos.isPermanentlyDenied ||
        await Permission.camera.isPermanentlyDenied ||
        await Permission.location.isPermanentlyDenied) {
      openAppSettings();
    }
  }
}
