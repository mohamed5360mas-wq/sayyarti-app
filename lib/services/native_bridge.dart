import 'package:flutter/services.dart';

class NativeBridge {
  static const _channel = MethodChannel('com.sayyarti/native');

  static Future<bool> shareText(String text, {String subject = 'تقرير سيارتي'}) async {
    try {
      final res = await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'subject': subject,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> dialNumber(String phone) async {
    try {
      final res = await _channel.invokeMethod<bool>('dialNumber', {
        'phone': phone,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openUrl(String url) async {
    try {
      final res = await _channel.invokeMethod<bool>('openUrl', {
        'url': url,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
