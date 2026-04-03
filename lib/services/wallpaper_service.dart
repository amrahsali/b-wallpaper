import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:typed_data';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:flutter_wallpaper_manager/flutter_wallpaper_manager.dart';
import 'package:permission_handler/permission_handler.dart';

class WallpaperService {
  static final _dio = Dio(BaseOptions(receiveTimeout: const Duration(seconds: 60)));

  static Future<void> _requestPerms() async {
    if (Platform.isAndroid) {
      await Permission.storage.request();
    } else {
      await Permission.photos.request();
    }
  }

  /// Download image bytes and save to the device gallery.
  static Future<bool> saveToGallery(String url) async {
    try {
      await _requestPerms();
      final res = await _dio.get(url, options: Options(responseType: ResponseType.bytes));
      final result = await ImageGallerySaverPlus.saveImage(
        Uint8List.fromList(res.data),
        name: 'bwallpaper_${DateTime.now().millisecondsSinceEpoch}',
        quality: 100,
      );
      return result['isSuccess'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Download to temp file and set as Android wallpaper.
  /// [location]: 1 = Home, 2 = Lock, 3 = Both
  static Future<bool> setAsWallpaper(String url, int location) async {
    if (!Platform.isAndroid) return false;
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/wp_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _dio.download(url, path);
      await WallpaperManager.setWallpaperFromFile(path, location);
      try { File(path).deleteSync(); } catch (_) {}
      return true;
    } catch (_) {
      return false;
    }
  }
}
