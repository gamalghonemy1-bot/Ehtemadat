import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import 'common.dart';

/// Scaffold for secondary screens (compare, prices, about): same look,
/// and the developer credit stays visible at the bottom.
class MalathScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? fab;
  const MalathScaffold({super.key, required this.body, this.title, this.actions, this.fab});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Directionality(
      textDirection: s.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title ?? s.t('app'), maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: actions,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: kHeroGradient)),
        ),
        body: SafeArea(child: body),
        floatingActionButton: fab,
        bottomNavigationBar: const SafeArea(top: false, child: CreditStrip()),
      ),
    );
  }
}
