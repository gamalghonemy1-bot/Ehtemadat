import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/distributor.dart';
import '../core/governorates.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Distributor network tab: nearest first when the location is known.
class DistributorsView extends StatefulWidget {
  const DistributorsView({super.key});
  @override
  State<DistributorsView> createState() => _DistributorsViewState();
}

class _DistributorsViewState extends State<DistributorsView> {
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

    String status = '';
    if (s.locating) {
      status = s.t('locating');
    } else if (s.locError != null) {
      status = s.t(s.locError!);
    } else if (s.userLat != null) {
      status = s.t('sorted_by');
    }

    return Column(children: [
      ScreenHeader(
        title: s.t('distributors'),
        subtitle: status,
        actions: [
          IconButton(
            tooltip: s.t('near_me'),
            onPressed: s.locating ? null : s.locate,
            icon: s.locating
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kGold))
                : const Icon(Icons.my_location, color: kGold),
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: TextField(
          onChanged: (v) => setState(() => q = v),
          decoration: InputDecoration(hintText: s.t('search_dist'), prefixIcon: const Icon(Icons.search, color: kMuted)),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        child: DropdownButtonFormField<String?>(
          value: gov,
          isExpanded: true,
          dropdownColor: kSurface,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.place_outlined, color: kMuted)),
          items: [
            DropdownMenuItem<String?>(value: null, child: Text(s.t('all_govs'))),
            for (final g in kGovs) DropdownMenuItem<String?>(value: g[0], child: Text(s.lang == 'ar' ? g[0] : g[1])),
          ],
          onChanged: (v) => setState(() => gov = v),
        ),
      ),
      if (s.distError != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(s.distError!, style: const TextStyle(fontSize: 11, color: kWarn)),
        ),
      Expanded(
        child: RefreshIndicator(
          color: kGold,
          onRefresh: () async {
            await s.loadDistributors();
            await s.locate();
          },
          child: list.isEmpty
              ? ListView(children: [EmptyState(icon: Icons.storefront_outlined, title: s.t('no_distributors'))])
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 90, top: 4),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _card(s, list[i]),
                ),
        ),
      ),
    ]);
  }

  Widget _card(AppState s, Distributor d) {
    final phones = d.phones.where((p) => RegExp(r'^\d{5,}$').hasMatch(p)).toList();
    final km = d.distanceKm;
    final mapUri = d.hasLocation
        ? 'https://www.google.com/maps/search/?api=1&query=${d.lat},${d.lng}'
        : (d.address.isNotEmpty ? 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(d.address)}' : null);
    String govLabel(String g) {
      if (s.lang == 'ar') return g;
      final m = kGovs.where((x) => x[0] == g);
      return m.isEmpty ? g : m.first[1];
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(d.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.3))),
              if (km != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: kGold.withOpacity(.14), borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold.withOpacity(.7))),
                  child: Text('${km.toStringAsFixed(1)} ${s.t('km')}', style: const TextStyle(color: kGold, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
            ]),
            if (km == null && s.userLat != null)
              Padding(padding: const EdgeInsets.only(top: 4), child: Text(s.t('no_location'), style: const TextStyle(fontSize: 11, color: kMuted))),
            if (d.address.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(d.address, style: const TextStyle(fontSize: 13, color: kMuted, height: 1.5))),
            if (d.governorates.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final g in d.governorates.take(6))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: kRaised, borderRadius: BorderRadius.circular(8)),
                      child: Text(govLabel(g), style: const TextStyle(fontSize: 11, color: kText)),
                    ),
                ]),
              ),
            if (d.brands.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('${s.t('brands_label')}: ${d.brands.join('، ')}', style: const TextStyle(fontSize: 12, color: kText, height: 1.5)),
              ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 6, children: [
              if (phones.isNotEmpty)
                FilledButton.icon(
                  style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => _open('tel:${phones.first}'),
                  icon: const Icon(Icons.call, size: 16),
                  label: Text(s.t('call')),
                ),
              if (phones.isNotEmpty)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => _open('https://wa.me/20${phones.first.replaceFirst(RegExp(r'^0'), '')}'),
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: Text(s.t('whatsapp')),
                ),
              if (mapUri != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => _open(mapUri),
                  icon: const Icon(Icons.map_outlined, size: 16),
                  label: Text(s.t('open_map')),
                ),
            ]),
          ]),
        ),
      ),
    );
  }
}
