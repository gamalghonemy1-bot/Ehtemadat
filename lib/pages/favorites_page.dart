import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../widgets/approval_card.dart';
import '../widgets/common.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final favs = s.items.where((a) => s.favorites.contains(a.id)).toList();
    return Column(children: [
      ScreenHeader(title: s.t('favorites'), subtitle: '${favs.length} ${s.t('fav_count')}'),
      Expanded(
        child: favs.isEmpty
            ? Center(child: EmptyState(icon: Icons.star_border_rounded, title: s.t('fav_empty'), hint: s.t('fav_empty_hint')))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 90, top: 4),
                itemCount: favs.length,
                itemBuilder: (_, i) => ApprovalCard(favs[i]),
              ),
      ),
    ]);
  }
}
