import 'package:flutter/services.dart';

import 'sticker_png.dart';

const _photos = MethodChannel('com.nkshub.nextcloudtalk/sticker_photo');

typedef StickerPhotoSelection = ({Uint8List photo, Future<Uint8List?>? motion});

Future<StickerPhotoSelection?> pickStickerPhotoOnIos() async {
  final selection = await _photos.invokeMapMethod<String, Object?>('pick');
  if (selection == null) return null;
  final photo = selection['photo'];
  if (photo is! Uint8List || photo.isEmpty) {
    throw const FormatException('Missing selected photo');
  }
  final token = selection['motion'];
  return (photo: photo, motion: token is String ? _motion(token) : null);
}

Future<Uint8List?> _motion(String token) async {
  try {
    final bytes = await _photos.invokeMethod<Uint8List>('motion', token);
    return bytes != null && StickerPng.inspect(bytes).frames > 1 ? bytes : null;
  } on FormatException {
    return null;
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}
