import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/approval_card.dart';
import '../widgets/malath_scaffold.dart';
import 'about_dev_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String q = '';
  String? cat;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cats = s.items.map((e) => e.category).toSet().toList();
    final list = s.items.where((a) => a.matches(q) && (cat == null || a.category == cat)).toList();

    return MalathScaffold(
      actions: [
        TextButton(onPressed: s.toggleLang, child: Text(s.t('lang'), style: const TextStyle(color: kGold))),
        IconButton(icon: const Icon(Icons.info_outline), tooltip: s.t('about'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutDevPage()))),
      ],
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          child: Text(s.t('sub'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.white60)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Text(
            s.fromServer
                ? (s.lang == 'ar' ? '● متصل بالسيرفر' : '● Connected to server')
                : (s.lang == 'ar' ? '● بيانات محلية: ' : '● Local data: ') + (s.error ?? ''),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: s.fromServer ? Colors.greenAccent : Colors.orangeAccent),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<Role>(
            segments: [
              ButtonSegment(value: Role.engineer, label: Text(s.t('engineer')), icon: const Icon(Icons.engineering)),
              ButtonSegment(value: Role.contractor, label: Text(s.t('contractor')), icon: const Icon(Icons.handyman)),
            ],
            selected: {s.role},
            onSelectionChanged: (v) => s.setRole(v.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              hintText: s.t('search'),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: kSurface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [
            _chip(s.t('all'), cat == null, () => setState(() => cat = null)),
            for (final c in cats) _chip(c, cat == c, () => setState(() => cat = c)),
          ]),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: s.load,
            child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: list.length + 1,
            itemBuilder: (_, i) => i == list.length
                ? Padding(padding: const EdgeInsets.all(16), child: Text(s.t('disclaimer'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.white54)))
                : ApprovalCard(list[i]),
          )),
        ),
      ]),
    );
  }

  Widget _chip(String label, bool sel, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: ChoiceChip(label: Text(label), selected: sel, onSelected: (_) => onTap(), selectedColor: kGold, labelStyle: TextStyle(color: sel ? kNavy : Colors.white)),
      );
}
