import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';

/// Every page in the app uses this scaffold so the developer
/// credit appears on all screens.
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
        appBar: AppBar(title: Text(title ?? s.t('app')), actions: actions),
        body: SafeArea(child: body),
        floatingActionButton: fab,
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          color: kSurface,
          child: SafeArea(
            top: false,
            child: Text(
              s.t('company'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: kGold, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ),
      ),
    );
  }
}
