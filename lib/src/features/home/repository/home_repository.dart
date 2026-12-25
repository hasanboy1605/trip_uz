import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:trip_uz/src/features/home/models/trip.dart';
abstract final class HomeRepository {
  static const _endpoint = String.fromEnvironment(
    'TRIPS_API',
    defaultValue: 'https://6b06aebd57fa1297bb5602c3.mockapi.io/api/v1/tickets',
  );
  static final url = Uri.parse(_endpoint);
  static const timeout = Duration(seconds: 15);
  static Object? _decode(http.Response response) => jsonDecode(utf8.decode(response.bodyBytes));
  static Future<Trip> addTrip(Trip trip, {http.Client? client}) async {
    final post = client?.post ?? http.post;
    try {
      final response = await post(
        url,
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode(trip.toJson()..remove('id')),
      ).timeout(timeout);
      if (response.statusCode >= 400) throw Exception('Qo‘shib bo‘lmadi');
      final data = _decode(response);
      if (data is Map &&
          (data['id'] is int || data['id'] is String && data['id'].trim().isNotEmpty)) {
        return Trip.fromJson({...trip.toJson(), 'id': data['id']});
      }
    } on Exception catch (e) {
      if (e is! FormatException && e is! http.ClientException && e is! TimeoutException) {
        rethrow;
      }
    }
    final failure = TimeoutException('Saqlangani tasdiqlanmadi');
    if (trip.image.isNotEmpty) {
      try {
        final trips = await getTrips(client: client);
        for (final saved in trips) {
          if (saved.image == trip.image) return saved;
        }
      } on Exception {
        throw failure;
      }
    }
    throw failure;
  }
  static Future<List<Trip>> getTrips({http.Client? client}) async {
    final get = client?.get ?? http.get;
    final response = await get(url).timeout(timeout);
    if (response.statusCode != 200) {
      throw Exception('Server xatosi (${response.statusCode})');
    }
    final data = _decode(response);
    if (data is! List) throw const FormatException('Ro‘yxat xato');
    final trips = <Trip>[];
    for (final item in data.whereType<Map>()) {
      try {
        final trip = Trip.fromJson(item);
        if (trip.id.isNotEmpty) trips.add(trip);
      } on FormatException {
        continue;
      }
    }
    if (data.isNotEmpty && trips.isEmpty) throw const FormatException('Sayohatlar xato');
    return trips;
  }
}
