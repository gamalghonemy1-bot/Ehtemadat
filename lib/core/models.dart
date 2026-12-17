import 'package:flutter/material.dart';
import 'config.dart';
import 'theme.dart';

enum ApprovalStatus { valid, soon, expired, renewing }

class Approval {
  final int id;
  final String category, company, brand, products, notes, imageId;
  final DateTime expiry;
  final bool renewing;
  final List<String> phones;
  Approval.fromJson(Map<String, dynamic> j)
      : id = j['id'] ?? int.tryParse('${j['\$id']}') ?? 0,
        category = j['category'],
        company = j['company'],
        brand = j['brand'] ?? '',
        products = j['products'],
        notes = j['notes'] ?? '',
        imageId = '${j['image_id'] ?? ''}',
        expiry = DateTime.parse(j['expiry']),
        renewing = j['renewing'] == true,
        phones = List<String>.from(j['phones'] ?? const []);

  String? get imageUrl => imageId.isEmpty
      ? null
      : '${Config.endpoint}/storage/buckets/${Config.bucketId}/files/$imageId/view?project=${Config.projectId}';

  int get daysLeft => expiry.difference(DateTime.now()).inDays;

  ApprovalStatus get status {
    if (daysLeft < 0) return renewing ? ApprovalStatus.renewing : ApprovalStatus.expired;
    if (daysLeft <= 60) return ApprovalStatus.soon;
    return ApprovalStatus.valid;
  }

  Color get color => switch (status) {
        ApprovalStatus.valid => kOk,
        ApprovalStatus.soon => kWarn,
        ApprovalStatus.renewing => kRenew,
        ApprovalStatus.expired => kBad,
      };

  Color get pillBg => switch (status) {
        ApprovalStatus.valid => kTileGreen,
        ApprovalStatus.soon => kTileYellow,
        ApprovalStatus.renewing => kTileOrange,
        ApprovalStatus.expired => kTileRed,
      };

  Color get pillFg => switch (status) {
        ApprovalStatus.valid => kOnTileGreen,
        ApprovalStatus.soon => kOnTileYellow,
        ApprovalStatus.renewing => kOnTileOrange,
        ApprovalStatus.expired => kOnTileRed,
      };

  String get statusKey => status.name;

  bool matches(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return true;
    return [company, brand, products, category].any((f) => f.toLowerCase().contains(s));
  }
}
