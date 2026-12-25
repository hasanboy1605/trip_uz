import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trip_uz/src/core/utils/hive_service.dart';
import 'package:trip_uz/src/core/utils/write_client.dart';
import 'package:trip_uz/src/features/profile/repository/image_repository.dart';
part 'image_state.dart';
class ImageCubit extends Cubit<ImageState> {
  ImageCubit({ImageRepository? repository, WriteClient? client})
    : _profile = true,
      images = repository ?? ImageRepository(),
      client = client ?? WriteClient(),
      super(ImageState(photo: HiveService.box.get('rasm') as Uint8List?));
  ImageCubit.trip({ImageRepository? repository, WriteClient? client})
    : _profile = false,
      images = repository ?? ImageRepository(),
      client = client ?? WriteClient(),
      super(const ImageState());
  final bool _profile;
  final ImageRepository images;
  final WriteClient client;
  Future<void> load() async {
    if (!_profile) return;
    final id = HiveService.box.get('profileImageId') as String?;
    if (id == null) return;
    try {
      final bytes = await client.read(id);
      if (!isClosed && !state.busy && HiveService.box.get('profileImageId') == id) {
        emit(ImageState(photo: bytes, draft: state.draft, error: state.error));
      }
    } catch (_) {
      if (!isClosed && state.photo == null && state.draft == null && !state.busy) {
        emit(const ImageState(error: 'Profil rasmi yuklanmadi.'));
      }
    }
  }
  void reset() {
    if (!isClosed && !state.busy) emit(ImageState(photo: state.photo));
  }
  Future<void> pick(bool gallery) async {
    if (state.busy) return;
    final previous = state;
    emit(ImageState(photo: previous.photo, draft: previous.draft, picking: true));
    try {
      final png = await images.pick(gallery, profile: _profile);
      if (!isClosed) emit(ImageState(photo: previous.photo, draft: png ?? previous.draft));
    } catch (error) {
      if (isClosed) return;
      emit(
        ImageState(
          photo: previous.photo,
          draft: previous.draft,
          error: ImageRepository.message(error),
        ),
      );
    }
  }
  Future<void> uploadTrip(Future<void> Function(String url) saveTrip) async {
    if (_profile || state.busy || state.saved) return;
    final draft = state.draft;
    if (draft == null) {
      emit(const ImageState(error: 'Avval rasm tanlang'));
      return;
    }
    emit(ImageState(draft: draft, saving: true));
    String? id;
    try {
      id = await client.upload(draft, profile: false);
      await saveTrip(WriteClient.url(id));
      if (!isClosed) emit(const ImageState(saved: true));
    } on TimeoutException {
      if (!isClosed) {
        emit(
          ImageState(
            draft: draft,
            error: id == null
                ? 'Rasm yuklanmadi.'
                : 'Saqlangani tasdiqlanmadi. Sayohatlar ro‘yxatini tekshiring.',
          ),
        );
      }
    } catch (_) {
      var message = 'Rasm yuklanmadi. Qayta urinib ko‘ring.';
      if (id != null) {
        message = 'Qo‘shib bo‘lmadi. Qayta urinib ko‘ring.';
        try {
          await client.discard(id);
        } catch (_) {
          message = 'Sayohat saqlanmadi. Rasm yopilganini tekshirib bo‘lmadi.';
        }
      }
      if (!isClosed) emit(ImageState(draft: draft, error: message));
    }
  }
  Future<void> save(String name) async {
    if (!_profile || state.busy || state.saved || name.trim().isEmpty) return;
    final previous = state;
    final draft = previous.draft;
    emit(ImageState(photo: previous.photo, draft: draft, saving: true));
    String? id;
    try {
      final data = <String, dynamic>{'ism': name.trim()};
      var photo = previous.photo;
      if (draft != null) {
        id = await client.upload(draft, profile: true);
        photo = await client.read(id);
        data.addAll({'profileImageId': id, 'rasm': photo});
      }
      await HiveService.box.putAll(data);
      if (!isClosed) emit(ImageState(photo: photo, saved: true));
    } catch (_) {
      if (id != null) {
        try {
          await client.discard(id);
        } catch (_) {}
      }
      if (isClosed) return;
      emit(
        ImageState(
          photo: previous.photo,
          draft: draft,
          error: 'Profil saqlanmadi. Qayta urinib ko‘ring.',
        ),
      );
    }
  }
}
