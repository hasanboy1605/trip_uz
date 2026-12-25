import 'package:flutter/material.dart';
import 'package:trip_uz/src/features/detail/screens/detail_screen.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
import 'package:trip_uz/src/features/main/screen/main_screen.dart';
abstract final class AppRouter {
  static const main = '/main';
  static const detail = '/detail';
  static Route<dynamic>? onGenerateRoute(RouteSettings route) {
    final trip = route.arguments;
    if (route.name == detail && trip is Trip) {
      return MaterialPageRoute(
        settings: route,
        builder: (_) => DetailScreen(trip: trip),
      );
    }
    if (route.name == main || route.name == detail) {
      return MaterialPageRoute(
        settings: const RouteSettings(name: main),
        builder: (_) => const MainScreen(),
      );
    }
    return null;
  }
}
