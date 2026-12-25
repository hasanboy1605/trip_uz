part of 'like_cubit.dart';
@immutable
abstract class LikeState {
  const LikeState({
    this.favorites = const [],
    this.tickets = const [],
    this.message = '',
    this.added,
  });
  final List<Trip> favorites;
  final List<Trip> tickets;
  final String message;
  final bool? added;
  bool contains(Trip trip) => favorites.any((item) => item.id == trip.id);
}
class LikeInitial extends LikeState {
  const LikeInitial();
}
class LikeLoadingState extends LikeState {
  const LikeLoadingState({required super.favorites, required super.tickets});
}
class LikeSuccessState extends LikeState {
  const LikeSuccessState({
    required super.favorites,
    required super.tickets,
    super.message,
    super.added,
  });
}
class LikeErrorState extends LikeState {
  const LikeErrorState({required super.message, required super.favorites, required super.tickets});
}
