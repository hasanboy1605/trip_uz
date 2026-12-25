import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:trip_uz/src/features/home/repository/home_repository.dart';
class DetailRepository {
  static Future<void> delete(String id) async {
    if (id.trim().isEmpty || id == '.' || id == '..') throw ArgumentError.value(id);
    final base = HomeRepository.url;
    final url = base.replace(pathSegments: [...base.pathSegments, id]);
    try {
      final response = await http.delete(url).timeout(HomeRepository.timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('O‘chirib bo‘lmadi');
      }
    } on TimeoutException {
      throw TimeoutException('Javob kechikdi. Sayohatlar ro‘yxatini yangilang.');
    } on http.ClientException {
      throw http.ClientException('Internet aloqasini tekshiring.');
    }
  }
}
