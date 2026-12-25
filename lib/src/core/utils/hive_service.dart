import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
final class HiveService {
  static const _boxName = 'trippass';
  static Box<dynamic> get box => Hive.box(_boxName);
  static Future<void> init() async {
    await Hive.initFlutter();
    final box = await Hive.openBox(_boxName);
    final tickets = box.get('tickets');
    if (tickets is! List) return;
    final favorites = List<Map>.from(box.get('favorites', defaultValue: const []));
    final ids = favorites.map((item) => item['id'].toString()).toSet();
    for (final item in tickets) {
      if (item is! Map || item['id'] == null) return;
      if (ids.add(item['id'].toString())) favorites.add(item);
    }
    await box.put('favorites', favorites);
    await box.delete('tickets');
  }
  HiveService(this._store);
  final Box<dynamic> _store;
  List<Trip> _read(String key) =>
      (_store.get(key, defaultValue: const []) as List).whereType<Map>().map((item) {
        final key = 'trip_phone_${item['id']}';
        final phone = item['phone']?.toString().trim() ?? '';
        final description = item['description'];
        return Trip.fromJson({
          ...item,
          if (description == 'Sinov tur paketi. Shaharning mashhur manzillari.') 'description': '',
          if (description == 'Sinov tur paketi. Registon va tarixiy obidalar.')
            'description': 'Registon va tarixiy obidalar.',
          if (phone.isEmpty) 'phone': _store.get(key, defaultValue: ''),
        });
      }).toList();
  Future<void> _save(String key, List<Trip> items) =>
      _store.put(key, items.map((item) => item.toJson()).toList());
  List<Trip> getFavorites() => _read('favorites');
  List<Trip> getTickets() => _read('purchasedTrips');
  Future<void> buy(Trip trip) async {
    final items = getTickets();
    if (items.any((item) => item.id == trip.id)) return;
    await _save('purchasedTrips', [trip, ...items]);
  }
  Future<bool> toggle(Trip trip) async {
    final items = getFavorites();
    final exists = items.any((item) => item.id == trip.id);
    if (exists) {
      items.removeWhere((item) => item.id == trip.id);
    } else {
      items.add(trip);
    }
    await _save('favorites', items);
    return !exists;
  }
}
