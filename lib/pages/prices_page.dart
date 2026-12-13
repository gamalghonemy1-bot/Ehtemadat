import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/api.dart';
import '../core/app_state.dart';
import '../core/distributor.dart';
import '../core/models.dart';
import '../core/price.dart';
import '../core/theme.dart';
import '../widgets/malath_scaffold.dart';

class PricesPage extends StatefulWidget {
  final Approval approval;
  const PricesPage(this.approval, {super.key});
  @override
  State<PricesPage> createState() => _PricesPageState();
}

class _PricesPageState extends State<PricesPage> {
  List<PriceLine> prices = [];
  bool loading = true;
  String? error;
  bool byPrice = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final s = context.read<AppState>();
    setState(() { loading = true; error = null; });
    try {
      final results = await Future.wait([
        s.loadDistributors(),
        Api.fetchPrices('${widget.approval.id}'),
      ]);
      prices = results[1] as List<PriceLine>;
    } catch (e) {
      error = e.toString();
    }
    if (s.userLat == null) s.locate();
    if (mounted) setState(() => loading = false);
  }

  Future<void> _open(String uri) => launchUrl(Uri.parse(uri), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final byOwner = <String, Distributor>{for (final d in s.distributors) d.ownerId: d};
    final rows = <MapEntry<PriceLine, Distributor>>[];
    for (final p in prices) {
      final d = byOwner[p.ownerId];
      if (d == null) continue; // only prices of published distributors are shown
      d.computeDistance(s.userLat, s.userLng);
      rows.add(MapEntry(p, d));
    }
    rows.sort((a, b) {
      if (byPrice) return a.key.price.compareTo(b.key.price);
      final x = a.value.distanceKm, y = b.value.distanceKm;
      if (x == null && y == null) return a.key.price.compareTo(b.key.price);
      if (x == null) return 1;
      if (y == null) return -1;
      return x.compareTo(y);
    });
    final cheapest = rows.isEmpty ? null : rows.map((e) => e.key.price).reduce((a, b) => a < b ? a : b);

    return MalathScaffold(
      title: widget.approval.company,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(s.t('sort_price')), icon: const Icon(Icons.savings_outlined)),
              ButtonSegment(value: false, label: Text(s.t('sort_near')), icon: const Icon(Icons.near_me_outlined)),
            ],
            selected: {byPrice},
            onSelectionChanged: (v) => setState(() => byPrice = v.first),
          ),
        ),
        if (error != null)
          Padding(padding: const EdgeInsets.all(8), child: Text(error!, style: const TextStyle(fontSize: 11, color: Colors.orangeAccent))),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: rows.isEmpty
                      ? ListView(children: [Padding(padding: const EdgeInsets.all(40), child: Center(child: Text(s.t('no_prices'))))])
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: rows.length,
                          itemBuilder: (_, i) => _card(s, rows[i].key, rows[i].value, rows[i].key.price == cheapest),
                        ),
                ),
        ),
      ]),
    );
  }

  Widget _card(AppState s, PriceLine p, Distributor d, bool isCheapest) {
    final phones = d.phones.where((x) => RegExp(r'^\d{5,}$').hasMatch(x)).toList();
    final km = d.distanceKm;
    final priceText = p.price == p.price.roundToDouble() ? p.price.toStringAsFixed(0) : p.price.toStringAsFixed(2);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isCheapest ? const BorderSide(color: Color(0xFF2E9E5B), width: 1.5) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(p.item, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('$priceText ${s.t('egp')}', style: const TextStyle(color: kGold, fontSize: 17, fontWeight: FontWeight.bold)),
              if (p.unit.isNotEmpty) Text('/ ${p.unit}', style: const TextStyle(fontSize: 11, color: Colors.white60)),
            ]),
          ]),
          if (isCheapest)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(s.t('cheapest'), style: const TextStyle(color: Color(0xFF2E9E5B), fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          const SizedBox(height: 6),
          Text(d.name, style: const TextStyle(fontSize: 14)),
          Text(
            [
              if (km != null) '${km.toStringAsFixed(1)} ${s.t('km')}',
              if (p.updatedDate.isNotEmpty) '${s.t('updated')} ${p.updatedDate}',
              if (p.notes.isNotEmpty) p.notes,
            ].join(' • '),
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Wrap(spacing: 8, runSpacing: 6, children: [
              if (phones.isNotEmpty) FilledButton.icon(onPressed: () => _open('tel:${phones.first}'), icon: const Icon(Icons.call, size: 18), label: Text(s.t('call'))),
              if (phones.isNotEmpty) OutlinedButton.icon(onPressed: () => _open('https://wa.me/20${phones.first.replaceFirst(RegExp(r'^0'), '')}'), icon: const Icon(Icons.chat, size: 18), label: Text(s.t('whatsapp'))),
            ]),
          ),
        ]),
      ),
    );
  }
}
