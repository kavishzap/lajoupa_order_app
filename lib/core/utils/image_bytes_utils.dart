import 'dart:convert';
import 'dart:typed_data';

class ImageBytesUtils {
  ImageBytesUtils._();

  static Uint8List? decodeBase64Image(String? source) {
    if (source == null || source.trim().isEmpty) return null;

    var payload = source.trim();

    if (payload.startsWith('data:')) {
      final commaIndex = payload.indexOf(',');
      if (commaIndex == -1) return null;
      payload = payload.substring(commaIndex + 1);
    }

    payload = payload.replaceAll(RegExp(r'\s'), '');

    try {
      return base64Decode(payload);
    } catch (_) {
      return null;
    }
  }
}
