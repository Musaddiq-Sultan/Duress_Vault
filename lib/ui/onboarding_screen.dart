import 'package:flutter/material.dart';
import '../main.dart';
import '../state/app_controller.dart';
import 'create_vault_screen.dart';
import 'setup_widgets.dart';
import 'theme.dart';
import 'widgets.dart';

/// First-run setup. Every step has safe defaults, so "Skip" goes straight to
/// creating a vault; everything here can be changed later in settings.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _i = 0;
  static const _count = 4;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _go(int i) {
    setState(() => _i = i);
    _page.animateToPage(i, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  void _create({bool import = false}) =>
      Navigator.of(context).pushNamed(Routes.create, arguments: CreateArgs(firstVault: true, import: import));

  @override
  Widget build(BuildContext context) {
    final last = _i == _count - 1;
    return ExitOnDoubleBack(
      onBack: () {
        if (_i == 0) return false;
        _go(_i - 1);
        return true;
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(children: [
            SizedBox(
              height: 52,
              child: Row(children: [
                if (_i > 0)
                  IconButton(onPressed: () => _go(_i - 1), icon: const Icon(Icons.arrow_back_rounded))
                else
                  const SizedBox(width: 48),
                Expanded(child: _Dots(index: _i, count: _count)),
                if (!last)
                  TextButton(onPressed: _create, child: const Text('Skip'))
                else
                  const SizedBox(width: 64),
              ]),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: const [_Welcome(), _Protection(), _Keys(), _Ready()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: last
                  ? Column(mainAxisSize: MainAxisSize.min, children: [
                      GradientButton(label: 'Create my first vault', icon: Icons.add_rounded, onPressed: _create),
                      const SizedBox(height: 6),
                      TextButton(onPressed: () => _create(import: true), child: const Text('Import an exported vault')),
                    ])
                  : GradientButton(label: _i == 0 ? 'Get started' : 'Continue', onPressed: () => _go(_i + 1)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int index, count;
  const _Dots({required this.index, required this.count});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var k = 0; k < count; k++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: k == index ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(color: k <= index ? C.primary : C.surface3, borderRadius: BorderRadius.circular(4)),
          ),
      ]);
}

/// Common layout of a setup step: header, explanation, optional content.
class _Step extends StatelessWidget {
  final Widget header;
  final String title;
  final String body;
  final List<Widget> children;
  const _Step({required this.header, required this.title, required this.body, this.children = const []});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        children: [
          Center(child: header),
          const SizedBox(height: 26),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
          const SizedBox(height: 10),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(color: C.textDim, fontSize: 15, height: 1.5)),
          const SizedBox(height: 18),
          ...children,
        ],
      );
}

class _IconHeader extends StatelessWidget {
  final IconData icon;
  const _IconHeader(this.icon);
  @override
  Widget build(BuildContext context) => Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          gradient: C.gradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [BoxShadow(color: C.primary.withValues(alpha: 0.3), blurRadius: 30, offset: const Offset(0, 10))],
        ),
        child: Icon(icon, size: 40, color: Colors.white),
      );
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const _Feature(this.icon, this.title, this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconBadge(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 2),
              Text(text, style: const TextStyle(color: C.textMute, height: 1.35)),
            ]),
          ),
        ]),
      );
}

class _Welcome extends StatelessWidget {
  const _Welcome();
  @override
  Widget build(BuildContext context) => const _Step(
        header: AppLogo(size: 96),
        title: 'Welcome to D-Vault',
        body: 'Private, encrypted storage for your photos, videos, files and notes.',
        children: [
          _Feature(Icons.enhanced_encryption_outlined, 'Strong encryption',
              'Everything stays encrypted on this phone. D-Vault never goes online.'),
          _Feature(Icons.layers_outlined, 'Separate vaults', 'Each PIN opens its own vault. No one can tell how many exist.'),
          _Feature(Icons.swap_horiz_rounded, 'Portable', 'Move a vault, still encrypted, to a computer or another phone.'),
        ],
      );
}

class _Protection extends StatelessWidget {
  const _Protection();
  @override
  Widget build(BuildContext context) => const _Step(
        header: _IconHeader(Icons.shield_outlined),
        title: 'Protect the app',
        body: 'Recommended settings are already on. Everything here is optional.',
        children: [
          ProtectionGroup(),
          SizedBox(height: 18),
          DuressGroup(showWipeAfter: false),
          SizedBox(height: 10),
          Text(
            'If you’re ever forced to unlock, the duress PIN silently erases every vault.',
            style: TextStyle(color: C.textMute, fontSize: 13, height: 1.4),
          ),
        ],
      );
}

class _Keys extends StatelessWidget {
  const _Keys();
  @override
  Widget build(BuildContext context) => const _Step(
        header: _IconHeader(Icons.touch_app_outlined),
        title: 'Secret shortcuts',
        body: 'On D-Vault’s lock screen, press and hold a number to open these. Tap a row to change its number.',
        children: [HoldKeysGroup()],
      );
}

class _Ready extends StatelessWidget {
  const _Ready();
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppController.I,
        builder: (context, _) => _Step(
          header: const _IconHeader(Icons.check_rounded),
          title: 'You’re all set',
          body: 'On D-Vault’s lock screen (the PIN screen), hold these buttons for ${holdSeconds(AppController.I.holdMs)}.',
          children: const [HoldKeysGroup(readOnly: true)],
        ),
      );
}
