import 'config.dart';

class Ad {
  final String id, title, link, company, imageId, status, startsAt, endsAt;

  Ad.fromJson(Map<String, dynamic> j)
      : id = '${j['\$id'] ?? ''}',
        title = '${j['title'] ?? ''}',
        link = '${j['link'] ?? ''}',
        company = '${j['company'] ?? ''}',
        imageId = '${j['image_id'] ?? ''}',
        status = '${j['status'] ?? ''}',
        startsAt = '${j['starts_at'] ?? ''}',
        endsAt = '${j['ends_at'] ?? ''}';

  String? get imageUrl => imageId.isEmpty
      ? null
      : '${Config.endpoint}/storage/buckets/${Config.bucketId}/files/$imageId/view?project=${Config.projectId}';

  /// Active, and today is inside the optional start/end dates (ISO dates compare as strings).
  bool get isLive {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return status == 'active' &&
        (startsAt.isEmpty || startsAt.compareTo(today) <= 0) &&
        (endsAt.isEmpty || endsAt.compareTo(today) >= 0);
  }
}
