import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'about_dev_page.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final online = s.fromServer;
    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        ScreenHeader(title: s.t('tab_more'), subtitle: s.t('more_sub')),
        _section(s.t('language')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.translate, color: kGold),
              title: Text(s.lang == 'ar' ? 'العربية' : 'English', style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: TextButton(onPressed: s.toggleLang, child: Text(s.t('lang'))),
              onTap: s.toggleLang,
            ),
          ),
        ),
        _section(s.t('data_status')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Card(
            child: ListTile(
              leading: Icon(online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined, color: online ? kOk : kWarn),
              title: Text(online ? s.t('connected') : s.t('local_data'), style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: (!online && s.error != null)
                  ? Text(s.error!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: kMuted))
                  : null,
              trailing: IconButton(
                tooltip: s.t('refresh'),
                icon: const Icon(Icons.refresh, color: kGold),
                onPressed: s.load,
              ),
            ),
          ),
        ),
        _section(s.t('developer')),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: DeveloperCard()),
        _section(s.t('notice')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline, color: kMuted, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(s.t('disclaimer'), style: const TextStyle(fontSize: 12, height: 1.7, color: kMuted))),
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 8),
        child: Text(t, style: const TextStyle(fontSize: 13, color: kGold, fontWeight: FontWeight.w700)),
      );
}
