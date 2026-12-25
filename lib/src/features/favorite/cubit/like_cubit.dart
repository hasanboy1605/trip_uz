import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';
import 'package:trip_uz/src/core/utils/hive_service.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
part 'like_state.dart';
class LikeCubit extends Cubit<LikeState> {
  LikeCubit(Box<dynamic> box) : _service = HiveService(box), super(const LikeInitial()) {
    refresh();
  }
  final HiveService _service;
  void refresh([String message = '', bool? added]) {
    if (isClosed) return;
    try {
      emit(
        LikeSuccessState(
          tickets: _service.getTickets(),
          favorites: _service.getFavorites(),
          message: message,
          added: added,
        ),
      );
    } catch (_) {
      _error('Saqlangan ma’lumotlarni o‘qib bo‘lmadi');
    }
  }
  Future<void> buy(Trip trip) async {
    if (isClosed) return;
    _loading();
    try {
      await _service.buy(trip);
      refresh();
    } catch (_) {
      _error('Chiptani saqlab bo‘lmadi');
    }
  }
  Future<void> toggle(Trip trip) async {
    if (isClosed) return;
    _loading();
    try {
      final added = await _service.toggle(trip);
      refresh(added ? 'Sevimlilarga saqlandi' : 'Sevimlilardan olib tashlandi', added);
    } catch (_) {
      _error('Saqlashda xatolik');
    }
  }
  void _loading() => emit(LikeLoadingState(tickets: state.tickets, favorites: state.favorites));
  void _error(String message) {
    if (isClosed) return;
    emit(LikeErrorState(tickets: state.tickets, favorites: state.favorites, message: message));
  }
}
