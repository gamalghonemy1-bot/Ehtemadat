import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../pages/prices_page.dart';
import 'common.dart';

/// One approval. The coloured edge and the validity meter carry the status at a glance.
class ApprovalCard extends StatelessWidget {
  final Approval a;
  const ApprovalCard(this.a, {super.key});

  Future<void> _open(String uri) => launchUrl(Uri.parse(uri), mode: LaunchMode.externalApplication);

  String _wa(String phone) => 'https://wa.me/20${phone.replaceFirst(RegExp(r'^0'), '')}';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final isEng = s.role == Role.engineer;
    final fav = s.favorites.contains(a.id);
    final cmp = s.compare.contains(a.id);
    final phones = a.phones.where((p) => RegExp(r'^\d{5,}$').hasMatch(p)).toList();
    final days = a.daysLeft;
    final meter = days < 0 ? 0.0 : (days / 365).clamp(0.0, 1.0);
    final remaining = days >= 0 ? '${s.t('left')} $days ${s.t('days')}' : '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kLine),
          boxShadow: const [BoxShadow(color: Color(0x0F0F2236), blurRadius: 6, offset: Offset(0, 1))],
        ),
        child: Container(
          decoration: BoxDecoration(border: BorderDirectional(start: BorderSide(color: a.color, width: 4))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (a.imageUrl != null)
              SizedBox(
                height: 140,
                width: double.infinity,
                child: Image.network(
                  a.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.category, style: const TextStyle(fontSize: 12, color: kGold, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 3),
                      Text(a.company, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.3)),
                      if (a.brand.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(a.brand, style: const TextStyle(fontSize: 12, color: kMuted)),
                        ),
                    ]),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.t('favorites'),
                    icon: Icon(fav ? Icons.star_rounded : Icons.star_border_rounded, color: fav ? kGold : kMuted),
                    onPressed: () => s.toggleFav(a.id),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  StatusPill(s.t(a.statusKey), a.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      [
                        '${s.t('expiry')} ${a.expiry.toIso8601String().substring(0, 10)}',
                        if (remaining.isNotEmpty) remaining,
                      ].join('  •  '),
                      style: const TextStyle(fontSize: 12, color: kMuted),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: meter,
                    minHeight: 4,
                    backgroundColor: kTrack,
                    valueColor: AlwaysStoppedAnimation(a.color),
                  ),
                ),
                if (a.products.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      a.products,
                      maxLines: isEng ? 4 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, height: 1.55, color: kText.withOpacity(.82)),
                    ),
                  ),
                const SizedBox(height: 10),
                Row(children: [
                  if (phones.isNotEmpty) ...[
                    isEng
                        ? OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                            onPressed: () => _open('tel:${phones.first}'),
                            icon: const Icon(Icons.call, size: 16),
                            label: Text(s.t('call')),
                          )
                        : FilledButton.icon(
                            style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
                            onPressed: () => _open('tel:${phones.first}'),
                            icon: const Icon(Icons.call, size: 16),
                            label: Text(s.t('call')),
                          ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                      onPressed: () => _open(_wa(phones.first)),
                      icon: const Icon(Icons.chat_bubble_outline, size: 16),
                      label: Text(s.t('whatsapp')),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.t('prices'),
                    icon: const Icon(Icons.sell_outlined, color: kMuted),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PricesPage(a))),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.t('compare'),
                    icon: Icon(Icons.compare_arrows_rounded, color: cmp ? kGold : kMuted),
                    style: cmp ? IconButton.styleFrom(backgroundColor: kGold.withOpacity(.15)) : null,
                    onPressed: () => s.toggleCompare(a.id),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
