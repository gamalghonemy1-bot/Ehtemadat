import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';

/// Thin developer credit shown at the bottom of every screen.
class CreditStrip extends StatelessWidget {
  const CreditStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Container(
      width: double.infinity,
      color: kRaised,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        s.t('company'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 11, color: kPrimary, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Hero band at the top of every tab: gradient, brand mark, title, optional search field.
class ScreenHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showMark;
  final List<Widget> actions;
  final Widget? bottom;
  const ScreenHeader({super.key, required this.title, this.subtitle, this.showMark = false, this.actions = const [], this.bottom});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 18),
      decoration: const BoxDecoration(
        gradient: kHeroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          if (showMark)
            Container(
              width: 42,
              height: 42,
              margin: const EdgeInsetsDirectional.only(end: 12),
              decoration: BoxDecoration(color: kSpark, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.bolt_rounded, color: kInk, size: 26),
            ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.25, color: kOnPrimary)),
              if (subtitle != null && subtitle!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle!, style: const TextStyle(fontSize: 12, color: Color(0xC7FFFFFF), height: 1.4)),
                ),
            ]),
          ),
          ...actions,
        ]),
        if (bottom != null)
          Padding(padding: const EdgeInsetsDirectional.only(top: 14, end: 8), child: bottom!),
      ]),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? hint;
  const EmptyState({super.key, required this.icon, required this.title, this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 56),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(color: kSurface, shape: BoxShape.circle, border: Border.all(color: kLine)),
          child: Icon(icon, color: kMuted, size: 30),
        ),
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        if (hint != null) ...[
          const SizedBox(height: 6),
          Text(hint!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: kMuted, height: 1.5)),
        ],
      ]),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  const StatusPill(this.text, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(.7)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }
}
