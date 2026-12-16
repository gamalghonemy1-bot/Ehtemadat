import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/ads_banner.dart';
import '../widgets/approval_card.dart';
import '../widgets/common.dart';

enum _Stat { valid, soon, expired }

/// First tab: the approvals list with search, status summary and category filters.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _search = TextEditingController();
  String q = '';
  String? cat;
  _Stat? stat;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _inStat(Approval a, _Stat st) => switch (st) {
        _Stat.valid => a.status == ApprovalStatus.valid,
        _Stat.soon => a.status == ApprovalStatus.soon,
        _Stat.expired => a.status == ApprovalStatus.expired || a.status == ApprovalStatus.renewing,
      };

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final all = s.items;
    int count(_Stat st) => all.where((a) => _inStat(a, st)).length;
    final cats = all.map((e) => e.category).toSet().toList();
    final list = all
        .where((a) => a.matches(q) && (cat == null || a.category == cat) && (stat == null || _inStat(a, stat!)))
        .toList();
    final filtered = q.isNotEmpty || cat != null || stat != null;

    final head = <Widget>[
      ScreenHeader(
        title: s.t('app'),
        subtitle: s.t('sub'),
        showMark: true,
        bottom: TextField(
                  controller: _search,
                  onChanged: (v) => setState(() => q = v),
                  decoration: InputDecoration(
                    hintText: s.t('search'),
                    prefixIcon: const Icon(Icons.search, color: kMuted),
                    suffixIcon: q.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close, color: kMuted, size: 20),
                            onPressed: () {
                              _search.clear();
                              setState(() => q = '');
                            },
                          ),
                  ),
                ),
        actions: [
          IconButton(
            tooltip: s.t('lang'),
            onPressed: s.toggleLang,
            icon: const Icon(Icons.translate, color: kOnPrimary),
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<Role>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: Role.engineer, label: Text(s.t('engineer')), icon: const Icon(Icons.engineering_outlined, size: 18)),
              ButtonSegment(value: Role.contractor, label: Text(s.t('contractor')), icon: const Icon(Icons.handyman_outlined, size: 18)),
            ],
            selected: {s.role},
            onSelectionChanged: (v) => s.setRole(v.first),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: Text(
          s.role == Role.engineer ? s.t('role_eng_hint') : s.t('role_con_hint'),
          style: const TextStyle(fontSize: 11, color: kMuted),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
        child: Row(children: [
          _statTile(s.t('stat_valid'), count(_Stat.valid), kOk, _Stat.valid),
          _statTile(s.t('stat_soon'), count(_Stat.soon), kWarn, _Stat.soon),
          _statTile(s.t('stat_expired'), count(_Stat.expired), kBad, _Stat.expired),
        ]),
      ),
      SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            _chip(s.t('all'), cat == null, () => setState(() => cat = null)),
            for (final c in cats) _chip(c, cat == c, () => setState(() => cat = c)),
          ],
        ),
      ),
      if (s.ads.isNotEmpty) AdsBanner(s.ads),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
        child: Row(children: [
          Text('${list.length} ${s.t('results')}', style: const TextStyle(fontSize: 12, color: kMuted)),
          const Spacer(),
          if (filtered)
            TextButton(
              onPressed: () => setState(() {
                _search.clear();
                q = '';
                cat = null;
                stat = null;
              }),
              child: Text(s.t('clear')),
            ),
        ]),
      ),
    ];

    final bodyCount = list.isEmpty ? 1 : list.length;
    return RefreshIndicator(
      color: kGold,
      onRefresh: s.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 90),
        itemCount: head.length + bodyCount + 1,
        itemBuilder: (_, i) {
          if (i < head.length) return head[i];
          final j = i - head.length;
          if (j == bodyCount) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(s.t('disclaimer'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: kMuted, height: 1.6)),
            );
          }
          if (list.isEmpty) {
            return s.loaded
                ? EmptyState(icon: Icons.search_off_rounded, title: s.t('no_results'), hint: s.t('no_results_hint'))
                : const Padding(padding: EdgeInsets.all(56), child: Center(child: CircularProgressIndicator(color: kGold)));
          }
          return ApprovalCard(list[j]);
        },
      ),
    );
  }

  Widget _statTile(String label, int n, Color c, _Stat st) {
    final sel = stat == st;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => stat = sel ? null : st),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: sel ? c.withOpacity(.16) : kSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sel ? c : kLine),
          ),
          child: Column(children: [
            Text('$n', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: c, height: 1.1)),
            const SizedBox(height: 3),
            Text(label, style: const TextStyle(fontSize: 11, color: kMuted)),
          ]),
        ),
      ),
    );
  }

  Widget _chip(String label, bool sel, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: sel,
          showCheckmark: false,
          onSelected: (_) => onTap(),
          selectedColor: kGold,
          backgroundColor: kSurface,
          side: BorderSide(color: sel ? kGold : kLine),
          shape: const StadiumBorder(),
          labelStyle: TextStyle(color: sel ? kOnPrimary : kText, fontWeight: FontWeight.w600, fontSize: 13),
        ),
      );
}
