import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:trip_uz/src/features/home/models/trip.dart';
import 'package:trip_uz/src/features/home/repository/home_repository.dart';
part 'home_state.dart';
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({this._client}) : super(const HomeLoadingState());
  final http.Client? _client;
  int _request = 0;
  Future<void> getData() async {
    final request = ++_request;
    emit(HomeLoadingState(trips: state.trips, filter: state.filter));
    try {
      final trips = await HomeRepository.getTrips(client: _client);
      if (isClosed || request != _request) return;
      emit(HomeSuccessState(trips: trips, filter: state.filter));
    } catch (e) {
      if (isClosed || request != _request) return;
      emit(
        HomeErrorState(
          networkError: e is http.ClientException || e is TimeoutException,
          errorText: e.toString(),
          trips: state.trips,
          filter: state.filter,
        ),
      );
    }
  }
  Future<void> addTrip(Trip trip) async {
    final saved = await HomeRepository.addTrip(trip, client: _client);
    if (isClosed) return;
    _request++;
    emit(HomeSuccessState(trips: [saved, ...state.trips.where((item) => item.id != saved.id)]));
  }
  void removeTrip(String id) {
    _request++;
    final trips = state.trips.where((item) => item.id != id).toList();
    emit(HomeSuccessState(trips: trips, filter: state.filter));
  }
  void filter(String value) {
    final current = state;
    if (current.filter == value) return;
    if (current is HomeLoadingState) {
      emit(HomeLoadingState(trips: current.trips, filter: value));
    } else if (current is HomeErrorState) {
      emit(
        HomeErrorState(
          networkError: current.networkError,
          errorText: current.errorText,
          trips: current.trips,
          filter: value,
        ),
      );
    } else {
      emit(HomeSuccessState(trips: current.trips, filter: value));
    }
  }
}
