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
        const SizedBox(height: 14),
        FeatureTile(
          icon: Icons.translate,
          tile: kTileYellow,
          onTile: kOnTileYellow,
          title: s.lang == 'ar' ? 'العربية' : 'English',
          subtitle: s.t('language'),
          trailing: TextButton(onPressed: s.toggleLang, child: Text(s.t('lang'))),
          onTap: s.toggleLang,
        ),
        FeatureTile(
          icon: online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
          tile: online ? kTileGreen : kTileOrange,
          onTile: online ? kOnTileGreen : kOnTileOrange,
          title: online ? s.t('connected') : s.t('local_data'),
          subtitle: (!online && s.error != null) ? s.error! : s.t('refresh'),
          trailing: const Icon(Icons.refresh, color: kInk),
          onTap: s.load,
        ),
        FeatureTile(
          icon: Icons.code_rounded,
          tile: kTileBlue,
          onTile: kOnTileBlue,
          title: s.t('dev_name'),
          subtitle: s.t('company'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutDevPage())),
        ),
        FeatureTile(
          icon: Icons.info_outline,
          tile: kTileRed,
          onTile: kOnTileRed,
          title: s.t('notice'),
          subtitle: s.t('disclaimer'),
          chevron: false,
        ),
      ],
    );
  }
}
