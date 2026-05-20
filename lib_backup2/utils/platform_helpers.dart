import 'dart:io';
import 'package:flutter/services.dart';

class PlatformHelpers {
  static const MethodChannel _channel = MethodChannel('app.channel.open_folder');

  static Future<bool> openFolder(String path) async {
    if (!Platform.isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('openFolder', {'path': path});
      return result == true;
    } on PlatformException {
      return false;
    }
  }
}
