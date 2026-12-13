import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/malath_scaffold.dart';

class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.items.where((a) => s.compare.contains(a.id)).toList();
    return MalathScaffold(
      title: s.t('compare'),
      actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () {
            s.clearCompare();
            Navigator.pop(context);
          },
        ),
      ],
      body: list.isEmpty
          ? Center(child: Text(s.t('compare_hint')))
          : ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(12),
              children: [for (final a in list) _column(s, a)],
            ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: kGold, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value.isEmpty ? '-' : value, style: const TextStyle(fontSize: 13, height: 1.4)),
        ]),
      );

  Widget _column(AppState s, Approval a) {
    final phones = a.phones.where((p) => RegExp(r'^\d{5,}$').hasMatch(p)).toList();
    final days = a.daysLeft;
    return SizedBox(
      width: 260,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (a.imageUrl != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    a.imageUrl!,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            Text(a.company, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: a.color.withOpacity(.18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: a.color),
              ),
              child: Text(s.t(a.statusKey), style: TextStyle(color: a.color, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            const SizedBox(height: 12),
            _row(s.t('expiry'), DateFormat('yyyy-MM-dd').format(a.expiry)),
            _row(s.t('daysleft'), days >= 0 ? '$days ${s.t('days')}' : s.t('expired')),
            _row(s.t('category'), a.category),
            _row(s.t('brand'), a.brand),
            _row(s.t('products'), a.products),
            _row(s.t('phones'), phones.join('\n')),
            if (phones.isNotEmpty)
              FilledButton.icon(
                onPressed: () => launchUrl(Uri.parse('tel:${phones.first}')),
                icon: const Icon(Icons.call, size: 18),
                label: Text(s.t('call')),
              ),
          ]),
        ),
      ),
    );
  }
}
