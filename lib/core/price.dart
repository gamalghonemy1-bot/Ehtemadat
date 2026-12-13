class PriceLine {
  final String id, ownerId, approvalId, item, unit, notes, updated;
  final double price;

  PriceLine.fromJson(Map<String, dynamic> j)
      : id = '${j['\$id'] ?? ''}',
        ownerId = '${j['owner_id'] ?? ''}',
        approvalId = '${j['approval_id'] ?? ''}',
        item = '${j['item'] ?? ''}',
        unit = '${j['unit'] ?? ''}',
        notes = '${j['notes'] ?? ''}',
        updated = '${j['\$updatedAt'] ?? ''}',
        price = (j['price'] as num?)?.toDouble() ?? 0;

  String get updatedDate => updated.length >= 10 ? updated.substring(0, 10) : '';
}
