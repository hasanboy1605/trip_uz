part of 'detail_cubit.dart';
abstract class DetailState {}
class DetailInitialState extends DetailState {}
class DetailLoadingState extends DetailState {}
class DetailDeletedState extends DetailState {}
class DetailErrorState extends DetailState {
  DetailErrorState([this.message = 'O‘chirib bo‘lmadi. Qayta urinib ko‘ring.']);
  final String message;
}
class DetailLinkErrorState extends DetailState {}
