import 'dart:math';

class Distributor {
  final String id, ownerId, name, address, notes;
  final List<String> phones, governorates, brands;
  final double? lat, lng;
  double? distanceKm;

  Distributor.fromJson(Map<String, dynamic> j)
      : id = '${j['\$id'] ?? ''}',
        ownerId = '${j['owner_id'] ?? ''}',
        name = '${j['name'] ?? ''}',
        address = '${j['address'] ?? ''}',
        notes = '${j['notes'] ?? ''}',
        phones = List<String>.from(j['phones'] ?? const []),
        governorates = List<String>.from(j['governorates'] ?? const []),
        brands = List<String>.from(j['brands'] ?? const []),
        lat = (j['lat'] as num?)?.toDouble(),
        lng = (j['lng'] as num?)?.toDouble();

  bool get hasLocation => lat != null && lng != null;

  void computeDistance(double? userLat, double? userLng) {
    distanceKm = (userLat != null && userLng != null && hasLocation)
        ? _haversine(userLat, userLng, lat!, lng!)
        : null;
  }

  bool matches(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return true;
    return name.toLowerCase().contains(s) ||
        brands.any((b) => b.toLowerCase().contains(s)) ||
        address.toLowerCase().contains(s);
  }
}

double _haversine(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double d) => d * pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
  return 2 * r * asin(sqrt(a));
}
