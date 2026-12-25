part of 'home_cubit.dart';
abstract class HomeState {
  const HomeState({this.trips = const [], this.filter = 'all'});
  final List<Trip> trips;
  final String filter;
  List<Trip> get visible =>
      filter == 'all' ? trips : trips.where((trip) => trip.kind == filter).toList();
}
class HomeLoadingState extends HomeState {
  const HomeLoadingState({super.trips, super.filter});
}
class HomeSuccessState extends HomeState {
  const HomeSuccessState({required super.trips, super.filter});
}
class HomeErrorState extends HomeState {
  const HomeErrorState({
    required this.errorText,
    this.networkError = false,
    super.trips,
    super.filter,
  });
  final String errorText;
  final bool networkError;
}
