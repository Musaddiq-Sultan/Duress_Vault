import 'package:flutter/material.dart';
import '../main.dart';
import '../state/app_controller.dart';
import 'keypad.dart';
import 'theme.dart';
import 'widgets.dart';

/// Lock screen. In this prototype the PIN is not checked; the working feature
/// is holding a digit to open a hidden screen (new vault, settings, recovery).
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pad = PinPadController();
  final app = AppController.I;
  String? _message;
  bool _actionRunning = false;

  @override
  void dispose() {
    _pad.dispose();
    super.dispose();
  }

  Future<void> _submit(String pin) async {
    _pad.clear();
    setState(() => _message = 'Unlocking with a PIN: coming soon');
  }

  bool _onHold(int digit) {
    if (_actionRunning) return false;
    final a = app.actionForDigit(digit);
    if (a == null) return false;
    _pad.clear();
    _run(a);
    return true;
  }

  Future<void> _run(HoldAction a) async {
    _actionRunning = true;
    setState(() => _message = null);
    try {
      switch (a) {
        case HoldAction.newVault:
          await Navigator.of(context).pushNamed(Routes.create);
        case HoldAction.settings:
          await Navigator.of(context).pushNamed(Routes.settings);
        case HoldAction.recovery:
          setState(() => _message = 'Recovery images: coming soon');
      }
    } finally {
      _actionRunning = false;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _message ?? 'Enter your PIN';
    return ExitOnDoubleBack(
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(center: Alignment(0, -1.1), radius: 1.3, colors: [C.glow, C.bg]),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const SizedBox(height: 12),
                      Column(children: [
                        const AppLogo(size: 64),
                        const SizedBox(height: 22),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Padding(
                            key: ValueKey(status),
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Text(status,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: _message != null ? C.warn : C.textDim, fontSize: 16, fontWeight: FontWeight.w500)),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 28),
                      PinPad(
                        controller: _pad,
                        onSubmit: _submit,
                        onHold: _onHold,
                        holdMs: app.holdMs,
                        scramble: app.scramble,
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
