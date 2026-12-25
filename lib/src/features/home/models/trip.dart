class Trip {
  const Trip({
    required this.id,
    required this.kind,
    required this.title,
    required this.origin,
    required this.destination,
    required this.start,
    required this.end,
    required this.price,
    required this.currency,
    required this.provider,
    required this.image,
    required this.map,
    required this.phone,
    this.description = '',
  });
  final String id,
      kind,
      title,
      origin,
      destination,
      start,
      end,
      currency,
      provider,
      image,
      map,
      phone,
      description;
  final num price;
  String get contactPhone => phone.trim();
  static String sana(String value) {
    final match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}:\d{2}))?',
    ).firstMatch(value.trim());
    if (match == null) return value;
    final time = match[4] == null ? '' : ' ${match[4]}';
    return '${int.parse(match[3]!)}.${match[2]}.${match[1]}$time';
  }
  factory Trip.fromJson(Map<dynamic, dynamic> json) {
    final id = json['id'];
    final price = num.tryParse('${json['price']}');
    if ((id is! String && id is! int) || price == null || !price.isFinite || price < 0) {
      throw const FormatException('ID yoki narx xato');
    }
    String field(String key, {bool optional = false}) {
      final value = json[key];
      if (value == null && optional) return '';
      if (value is! String) throw FormatException(key);
      return value;
    }
    return Trip(
      id: id.toString().trim(),
      kind: field('kind'),
      title: field('title'),
      origin: field('origin'),
      destination: field('destination'),
      start: field('start'),
      end: field('end', optional: true),
      price: price,
      currency: field('currency'),
      provider: field('provider'),
      image: field('image', optional: true),
      map: field('map', optional: true),
      phone: field('phone', optional: true),
      description: field('description', optional: true),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'title': title,
    'origin': origin,
    'destination': destination,
    'start': start,
    'end': end,
    'price': price,
    'currency': currency,
    'provider': provider,
    'image': image,
    'map': map,
    'phone': phone,
    if (description.isNotEmpty) 'description': description,
  };
}
