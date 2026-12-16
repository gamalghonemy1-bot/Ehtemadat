import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/malath_scaffold.dart';

/// Developer card: used inside the "More" tab and on the standalone about screen.
class DeveloperCard extends StatelessWidget {
  const DeveloperCard({super.key});
  static const phones = ['01027488896', '01125095956'];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: kSpark, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.code_rounded, color: kInk, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('dev_name'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(s.t('company'), style: const TextStyle(fontSize: 13, color: kGold, fontWeight: FontWeight.w500)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          const Divider(height: 1),
          for (final p in phones)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                const Icon(Icons.phone_outlined, size: 18, color: kMuted),
                const SizedBox(width: 10),
                Expanded(child: Text(p, textDirection: TextDirection.ltr, textAlign: TextAlign.start, style: const TextStyle(fontSize: 15))),
                IconButton(
                  tooltip: s.t('call'),
                  icon: const Icon(Icons.call, color: kGold, size: 20),
                  onPressed: () => launchUrl(Uri.parse('tel:$p')),
                ),
                IconButton(
                  tooltip: s.t('whatsapp'),
                  icon: const Icon(Icons.chat_bubble_outline, color: kGold, size: 20),
                  onPressed: () => launchUrl(Uri.parse('https://wa.me/20${p.substring(1)}'), mode: LaunchMode.externalApplication),
                ),
              ]),
            ),
        ]),
      ),
    );
  }
}

class AboutDevPage extends StatelessWidget {
  const AboutDevPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return MalathScaffold(
      title: s.t('about'),
      body: ListView(padding: const EdgeInsets.all(16), children: const [DeveloperCard()]),
    );
  }
}
