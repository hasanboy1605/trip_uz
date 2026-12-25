part of 'image_cubit.dart';
class ImageState {
  const ImageState({
    this.photo,
    this.draft,
    this.picking = false,
    this.saving = false,
    this.saved = false,
    this.error,
  });
  final Uint8List? photo, draft;
  final bool picking, saving, saved;
  final String? error;
  bool get busy => picking || saving;
}
