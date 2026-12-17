import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// First-launch welcome screen: logo, app name, developer contacts and a Start button.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _code = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _open(String uri) => launchUrl(Uri.parse(uri), mode: LaunchMode.externalApplication);

  void _start(AppState s) {
    if (Config.accessCode.isNotEmpty && _code.text.trim() != Config.accessCode) {
      setState(() => _wrong = true);
      return;
    }
    s.setWelcomed();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Directionality(
      textDirection: s.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: kBg,
        body: SafeArea(
          child: Column(children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: TextButton(onPressed: s.toggleLang, child: Text(s.t('lang'))),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const BrandMark(size: 132, circle: true),
                    const SizedBox(height: 26),
                    Text(s.t('app'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.3)),
                    const SizedBox(height: 8),
                    Text(s.t('welcome_sub'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: kMuted, height: 1.6)),
                    const SizedBox(height: 30),
                    Text(s.t('regards'), style: const TextStyle(fontSize: 14, color: kMuted)),
                    const SizedBox(height: 4),
                    Text(s.t('dev_full'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: _pill('01125095956', Icons.call_outlined, () => _open('tel:01125095956'))),
                      const SizedBox(width: 10),
                      Expanded(child: _pill('01027488896', Icons.chat_bubble_outline, () => _open('https://wa.me/201027488896'))),
                    ]),
                    if (Config.accessCode.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      TextField(
                        controller: _code,
                        obscureText: true,
                        onChanged: (_) => setState(() => _wrong = false),
                        decoration: InputDecoration(labelText: s.t('access_code'), errorText: _wrong ? s.t('wrong_code') : null),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                        onPressed: () => _start(s),
                        child: Text(s.t('start'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            const CreditStrip(),
          ]),
        ),
      ),
    );
  }

  Widget _pill(String phone, IconData icon, VoidCallback onTap) => Material(
        color: kSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: kLine)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(phone, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Icon(icon, color: kOk, size: 20),
            ]),
          ),
        ),
      );
}
