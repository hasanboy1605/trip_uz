import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
class ImageRepository {
  static const _limit = 10 * 1024 * 1024;
  Future<Uint8List?> select(bool gallery) async {
    if (!gallery) {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (file == null) return null;
      if ((await file.length() ?? 0) > _limit) throw const FormatException();
      return file.readAsBytes();
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        return await const MethodChannel('trip_uz/gallery').invokeMethod<Uint8List>('pick');
      } on MissingPluginException {
        return _gallery();
      }
    }
    return _gallery();
  }
  Future<Uint8List?> _gallery() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (photo == null) return null;
    if (await photo.length() > _limit) throw const FormatException();
    return photo.readAsBytes();
  }
  Future<Uint8List> _prepare(Uint8List bytes, int size) async {
    if (bytes.isEmpty || bytes.length > _limit) throw const FormatException();
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(bytes),
      getTargetSize: (w, h) => ui.TargetImageSize(
        width: w >= h && w > size ? size : null,
        height: h > w && h > size ? size : null,
      ),
    );
    ui.Image? image;
    try {
      image = (await codec.getNextFrame()).image;
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw const FormatException();
      return data.buffer.asUint8List();
    } finally {
      image?.dispose();
      codec.dispose();
    }
  }
  Future<Uint8List?> pick(bool gallery, {bool profile = false}) async {
    final bytes = await select(gallery);
    if (bytes == null) return null;
    return _prepare(bytes, profile ? 400 : 1100);
  }
  static String message(Object error) {
    if (error is PlatformException &&
        RegExp('denied|access|permission|restricted', caseSensitive: false).hasMatch(error.code)) {
      return 'Ruxsat berilmadi. Qurilma sozlamalarini tekshiring.';
    }
    return 'Rasm ochilmadi. 10 MB dan kichik rasm tanlang.';
  }
}
