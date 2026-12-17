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
      decoration: const BoxDecoration(color: kBg, border: Border(top: BorderSide(color: kLine))),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.bolt_rounded, size: 14, color: kAmber),
        const SizedBox(width: 4),
        Text(s.t('company'), style: const TextStyle(fontSize: 11, color: kMuted, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// App logo: ink tile with the amber bolt.
class BrandMark extends StatelessWidget {
  final double size;
  final bool circle;
  const BrandMark({super.key, this.size = 56, this.circle = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: kInk, borderRadius: BorderRadius.circular(circle ? size / 2 : size * .29)),
      child: Icon(Icons.bolt_rounded, color: kAmber, size: size * .55),
    );
  }
}

/// White rounded-square button used on the yellow header band.
class HeaderButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final Widget? child;
  const HeaderButton({super.key, required this.icon, this.tooltip, this.onPressed, this.child});

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: kSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: SizedBox(width: 48, height: 48, child: Center(child: child ?? Icon(icon, color: kInk, size: 22))),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: tooltip == null ? btn : Tooltip(message: tooltip!, child: btn),
    );
  }
}

/// Butter-yellow header band at the top of every tab.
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
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 18),
      decoration: const BoxDecoration(
        color: kHero,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          if (showMark) const Padding(padding: EdgeInsetsDirectional.only(end: 14), child: BrandMark()),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.25, color: kInk)),
              if (subtitle != null && subtitle!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(subtitle!, style: const TextStyle(fontSize: 12, color: kMuted, height: 1.45)),
                ),
            ]),
          ),
          ...actions,
        ]),
        if (bottom != null) Padding(padding: const EdgeInsets.only(top: 14), child: bottom!),
      ]),
    );
  }
}

/// Row card with a pastel icon tile, like the tiles on the main menu.
class FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color tile, onTile;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool chevron;
  const FeatureTile({
    super.key,
    required this.icon,
    required this.tile,
    required this.onTile,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.chevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Material(
        color: kSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: kLine)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: tile, borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: onTile, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(subtitle!, style: const TextStyle(fontSize: 12, color: kMuted, height: 1.5)),
                    ),
                ]),
              ),
              if (trailing != null)
                trailing!
              else if (chevron)
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(color: kBg, shape: BoxShape.circle),
                  child: Icon(rtl ? Icons.chevron_left : Icons.chevron_right, color: kInk, size: 20),
                ),
            ]),
          ),
        ),
      ),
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
          width: 68,
          height: 68,
          decoration: BoxDecoration(color: kTileYellow, borderRadius: BorderRadius.circular(20)),
          child: Icon(icon, color: kOnTileYellow, size: 32),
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

/// Pastel status pill: tinted background, dark text.
class StatusPill extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const StatusPill(this.text, this.bg, this.fg, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }
}
