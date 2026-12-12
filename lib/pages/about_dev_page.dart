import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/malath_scaffold.dart';

class AboutDevPage extends StatelessWidget {
  const AboutDevPage({super.key});
  static const phones = ['01027488896', '01125095956'];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return MalathScaffold(
      title: s.t('about'),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 12),
        const Icon(Icons.code_rounded, size: 64, color: kGold),
        const SizedBox(height: 12),
        Text(s.t('dev_name'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(s.t('company'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: kGold)),
        const SizedBox(height: 24),
        for (final p in phones)
          Card(
            child: ListTile(
              title: Text(p, textDirection: TextDirection.ltr, textAlign: TextAlign.center),
              leading: IconButton(icon: const Icon(Icons.call, color: kGold), onPressed: () => launchUrl(Uri.parse('tel:$p'))),
              trailing: IconButton(icon: const Icon(Icons.chat, color: kGold), onPressed: () => launchUrl(Uri.parse('https://wa.me/20${p.substring(1)}'), mode: LaunchMode.externalApplication)),
            ),
          ),
      ]),
    );
  }
}
