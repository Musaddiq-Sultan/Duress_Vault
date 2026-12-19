import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'keypad.dart';
import 'theme.dart';

/// Full-screen PIN entry. With [confirmStep] the PIN must be typed twice.
/// Nothing is checked or stored in this prototype.
class PinPromptScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool confirmStep;
  const PinPromptScreen({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.lock_outline_rounded,
    this.confirmStep = false,
  });

  @override
  State<PinPromptScreen> createState() => _PinPromptScreenState();
}

class _PinPromptScreenState extends State<PinPromptScreen> {
  final _pad = PinPadController();
  String? _first;
  String? _error;

  @override
  void dispose() {
    _pad.dispose();
    super.dispose();
  }

  Future<void> _submit(String pin) async {
    if (widget.confirmStep && _first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
      _pad.clear();
      return;
    }
    if (widget.confirmStep && pin != _first) {
      setState(() {
        _first = null;
        _error = 'PINs don’t match. Try again.';
      });
      _pad.error();
      return;
    }
    Navigator.pop(context, pin);
  }

  @override
  Widget build(BuildContext context) {
    final confirming = widget.confirmStep && _first != null;
    return Scaffold(
      appBar: AppBar(leading: const CloseButton()),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(color: C.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                        child: Icon(widget.icon, color: C.primaryBright, size: 30),
                      ),
                      const SizedBox(height: 18),
                      Text(confirming ? 'Confirm PIN' : widget.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          _error ?? (confirming ? 'Enter the same PIN again' : widget.subtitle),
                          key: ValueKey(_error ?? confirming),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _error != null ? C.danger : C.textDim, height: 1.4),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  PinPad(
                    controller: _pad,
                    onSubmit: _submit,
                    holdMs: AppController.I.holdMs,
                    scramble: AppController.I.scramble,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for a new PIN, typed twice. Returns null if the user closes the screen.
Future<String?> askNewPin(BuildContext context, {required String title, String? subtitle}) =>
    Navigator.of(context).push<String>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PinPromptScreen(
        title: title,
        subtitle: subtitle ?? 'Choose $kMinPin–$kMaxPin digits',
        icon: Icons.password_rounded,
        confirmStep: true,
      ),
    ));
