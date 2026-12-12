import 'package:flutter/material.dart';

enum ApprovalStatus { valid, soon, expired, renewing }

class Approval {
  final int id;
  final String category, company, brand, products, notes;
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
        expiry = DateTime.parse(j['expiry']),
        renewing = j['renewing'] == true,
        phones = List<String>.from(j['phones'] ?? const []);

  int get daysLeft => expiry.difference(DateTime.now()).inDays;

  ApprovalStatus get status {
    if (daysLeft < 0) return renewing ? ApprovalStatus.renewing : ApprovalStatus.expired;
    if (daysLeft <= 60) return ApprovalStatus.soon;
    return ApprovalStatus.valid;
  }

  Color get color => switch (status) {
        ApprovalStatus.valid => const Color(0xFF2E9E5B),
        ApprovalStatus.soon => const Color(0xFFE0A800),
        ApprovalStatus.renewing => const Color(0xFFE8772E),
        ApprovalStatus.expired => const Color(0xFFD64545),
      };

  String get statusKey => status.name;

  bool matches(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return true;
    return [company, brand, products, category].any((f) => f.toLowerCase().contains(s));
  }
}
