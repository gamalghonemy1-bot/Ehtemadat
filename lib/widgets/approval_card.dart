import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../pages/prices_page.dart';

class ApprovalCard extends StatelessWidget {
  final Approval a;
  const ApprovalCard(this.a, {super.key});

  Future<void> _open(String uri) => launchUrl(Uri.parse(uri), mode: LaunchMode.externalApplication);

  String _wa(String phone) {
    final p = phone.replaceFirst(RegExp(r'^0'), '');
    return 'https://wa.me/20$p';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final isEng = s.role == Role.engineer;
    final fav = s.favorites.contains(a.id);
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: a.color.withOpacity(.18), borderRadius: BorderRadius.circular(20), border: Border.all(color: a.color)),
      child: Text(s.t(a.statusKey), style: TextStyle(color: a.color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
    final phones = a.phones.where((p) => RegExp(r'^\d{5,}$').hasMatch(p)).toList();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (a.imageUrl != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  a.imageUrl!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          Row(children: [
            Expanded(child: Text(a.company, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
            IconButton(
              tooltip: s.t('prices'),
              icon: const Icon(Icons.sell_outlined, color: Colors.white54),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PricesPage(a))),
            ),
            IconButton(
              tooltip: s.t('compare'),
              icon: Icon(Icons.compare_arrows, color: s.compare.contains(a.id) ? kGold : Colors.white54),
              onPressed: () => s.toggleCompare(a.id),
            ),
            IconButton(
              icon: Icon(fav ? Icons.star : Icons.star_border, color: kGold),
              onPressed: () => s.toggleFav(a.id),
            ),
          ]),
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            badge,
            Text('${s.t('expiry')} ${DateFormat('yyyy-MM-dd').format(a.expiry)}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
            Text(a.category, style: const TextStyle(fontSize: 12, color: kGold)),
          ]),
          if (a.brand.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(a.brand, style: const TextStyle(color: Colors.white70))),
          // Engineer: specs/approvals first. Contractor: contact first.
          if (isEng) Padding(padding: const EdgeInsets.only(top: 8), child: Text(a.products, style: const TextStyle(fontSize: 13, height: 1.5))),
          if (!isEng && a.products.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(a.products, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.white70))),
          if (phones.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(spacing: 8, children: [
                FilledButton.icon(onPressed: () => _open('tel:${phones.first}'), icon: const Icon(Icons.call, size: 18), label: Text(s.t('call'))),
                OutlinedButton.icon(onPressed: () => _open(_wa(phones.first)), icon: const Icon(Icons.chat, size: 18), label: Text(s.t('whatsapp'))),
              ]),
            ),
        ]),
      ),
    );
  }
}
