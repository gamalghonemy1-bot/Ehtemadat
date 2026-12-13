import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/distributor.dart';
import '../core/governorates.dart';
import '../core/theme.dart';
import '../widgets/malath_scaffold.dart';

class DistributorsPage extends StatefulWidget {
  const DistributorsPage({super.key});
  @override
  State<DistributorsPage> createState() => _DistributorsPageState();
}

class _DistributorsPageState extends State<DistributorsPage> {
  String q = '';
  String? gov;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = context.read<AppState>();
      s.loadDistributors();
      if (s.userLat == null) s.locate();
    });
  }

  Future<void> _open(String uri) => launchUrl(Uri.parse(uri), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    for (final d in s.distributors) {
      d.computeDistance(s.userLat, s.userLng);
    }
    final list = s.distributors
        .where((d) => d.matches(q) && (gov == null || d.governorates.contains(gov)))
        .toList()
      ..sort((a, b) {
        final x = a.distanceKm, y = b.distanceKm;
        if (x == null && y == null) return a.name.compareTo(b.name);
        if (x == null) return 1;
        if (y == null) return -1;
        return x.compareTo(y);
      });

    String status;
    if (s.locating) {
      status = s.t('locating');
    } else if (s.locError != null) {
      status = s.t(s.locError!);
    } else if (s.userLat != null) {
      status = s.t('sorted_by');
    } else {
      status = '';
    }

    return MalathScaffold(
      title: s.t('distributors'),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(children: [
            FilledButton.icon(
              onPressed: s.locating ? null : s.locate,
              icon: const Icon(Icons.my_location, size: 18),
              label: Text(s.t('near_me')),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(status, style: const TextStyle(fontSize: 12, color: Colors.white70))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: TextField(
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              hintText: s.t('search_dist'),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: kSurface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: DropdownButtonFormField<String?>(
            value: gov,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: kSurface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(s.t('all_govs'))),
              for (final g in kGovs)
                DropdownMenuItem<String?>(value: g[0], child: Text(s.lang == 'ar' ? g[0] : g[1])),
            ],
            onChanged: (v) => setState(() => gov = v),
          ),
        ),
        if (s.distError != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(s.distError!, style: const TextStyle(fontSize: 11, color: Colors.orangeAccent)),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await s.loadDistributors();
              await s.locate();
            },
            child: list.isEmpty
                ? ListView(children: [
                    Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(child: Text(s.t('no_distributors'))),
                    ),
                  ])
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _card(s, list[i]),
                  ),
          ),
        ),
      ]),
    );
  }

  Widget _card(AppState s, Distributor d) {
    final phones = d.phones.where((p) => RegExp(r'^\d{5,}$').hasMatch(p)).toList();
    final km = d.distanceKm;
    final mapUri = d.hasLocation
        ? 'https://www.google.com/maps/search/?api=1&query=${d.lat},${d.lng}'
        : (d.address.isNotEmpty
            ? 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(d.address)}'
            : null);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(d.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
            if (km != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: kGold.withOpacity(.18), borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold)),
                child: Text('${km.toStringAsFixed(1)} ${s.t('km')}', style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
          ]),
          if (km == null && s.userLat != null)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(s.t('no_location'), style: const TextStyle(fontSize: 11, color: Colors.white54))),
          if (d.address.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(d.address, style: const TextStyle(color: Colors.white70))),
          if (d.governorates.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                d.governorates.map((g) => s.lang == 'ar' ? g : (kGovs.where((x) => x[0] == g).isEmpty ? g : kGovs.firstWhere((x) => x[0] == g)[1])).join(' • '),
                style: const TextStyle(fontSize: 12, color: kGold),
              ),
            ),
          if (d.brands.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text('${s.t('brands_label')}: ${d.brands.join('، ')}', style: const TextStyle(fontSize: 12))),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Wrap(spacing: 8, runSpacing: 6, children: [
              if (phones.isNotEmpty) FilledButton.icon(onPressed: () => _open('tel:${phones.first}'), icon: const Icon(Icons.call, size: 18), label: Text(s.t('call'))),
              if (phones.isNotEmpty) OutlinedButton.icon(onPressed: () => _open('https://wa.me/20${phones.first.replaceFirst(RegExp(r'^0'), '')}'), icon: const Icon(Icons.chat, size: 18), label: Text(s.t('whatsapp'))),
              if (mapUri != null) OutlinedButton.icon(onPressed: () => _open(mapUri), icon: const Icon(Icons.map_outlined, size: 18), label: Text(s.t('open_map'))),
            ]),
          ),
        ]),
      ),
    );
  }
}
