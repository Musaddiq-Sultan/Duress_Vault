import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

const kMinPin = 4;
const kMaxPin = 8;

/// Controller to drive a [PinPad] from outside (clear, shake, busy).
class PinPadController extends ChangeNotifier {
  String _pin = '';
  bool _busy = false;
  int _shake = 0;
  String get pin => _pin;
  bool get busy => _busy;

  set busy(bool v) {
    _busy = v;
    notifyListeners();
  }

  void clear() {
    _pin = '';
    notifyListeners();
  }

  void error() {
    _pin = '';
    _shake++;
    notifyListeners();
  }

  void _add(String d) {
    if (_pin.length < kMaxPin) {
      _pin += d;
      notifyListeners();
    }
  }

  void _back() {
    if (_pin.isNotEmpty) {
      _pin = _pin.substring(0, _pin.length - 1);
      notifyListeners();
    }
  }
}

/// PIN dots + numeric keypad. Digits register on release so a digit key can also
/// be held for [holdMs] to trigger a hidden action via [onHold] (no visual cue).
class PinPad extends StatefulWidget {
  final PinPadController controller;
  final Future<void> Function(String pin) onSubmit;
  final bool Function(int digit)? onHold;
  final int holdMs;
  final bool scramble;
  final bool enabled;
  const PinPad({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.onHold,
    this.holdMs = 1500,
    this.scramble = false,
    this.enabled = true,
  });

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  late List<int> _order;

  @override
  void initState() {
    super.initState();
    _shuffle();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(PinPad old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    if (old.scramble != widget.scramble) _shuffle();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  int _lastShake = 0;
  void _changed() {
    final c = widget.controller;
    if (c._shake != _lastShake) {
      _lastShake = c._shake;
      if (widget.scramble) _shuffle();
    }
    if (mounted) setState(() {});
  }

  void _shuffle() {
    _order = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0];
    if (widget.scramble) _order.shuffle(Random.secure());
  }

  bool get _active => widget.enabled && !widget.controller.busy;

  void _digit(int d) {
    if (!_active) return;
    HapticFeedback.selectionClick();
    widget.controller._add('$d');
  }

  void _submit() {
    final c = widget.controller;
    if (!_active || c.pin.length < kMinPin) {
      if (c.pin.isNotEmpty && c.pin.length < kMinPin) HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.lightImpact();
    widget.onSubmit(c.pin);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    Widget key(int d) => _Key(
          label: '$d',
          enabled: _active,
          holdMs: widget.holdMs,
          onTap: () => _digit(d),
          onHold: widget.onHold == null ? null : () => _active && widget.onHold!(d),
        );
    final rows = [
      [key(_order[0]), key(_order[1]), key(_order[2])],
      [key(_order[3]), key(_order[4]), key(_order[5])],
      [key(_order[6]), key(_order[7]), key(_order[8])],
      [
        _Key(
          icon: Icons.backspace_outlined,
          subtle: true,
          enabled: _active && c.pin.isNotEmpty,
          holdMs: 450,
          onTap: () {
            HapticFeedback.selectionClick();
            c._back();
          },
          onHold: () {
            c.clear();
            return true;
          },
        ),
        key(_order[9]),
        _Key(
          icon: Icons.arrow_forward_rounded,
          primary: true,
          enabled: _active && c.pin.length >= kMinPin,
          onTap: _submit,
        ),
      ],
    ];
    return Column(mainAxisSize: MainAxisSize.min, children: [
      PinDots(length: c.pin.length, shake: c._shake, busy: c.busy),
      const SizedBox(height: 28),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          children: [
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: r),
              ),
          ],
        ),
      ),
    ]);
  }
}

class _Key extends StatefulWidget {
  final String? label;
  final IconData? icon;
  final bool enabled;
  final bool primary;
  final bool subtle;
  final int holdMs;
  final VoidCallback onTap;
  final bool Function()? onHold;
  const _Key({
    this.label,
    this.icon,
    required this.enabled,
    required this.onTap,
    this.onHold,
    this.holdMs = 1500,
    this.primary = false,
    this.subtle = false,
  });
  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _down = false;
  bool _consumed = false;
  Timer? _timer;
  int? _pointer;

  void _start(PointerDownEvent e) {
    if (_pointer != null || !widget.enabled) return;
    _pointer = e.pointer;
    _consumed = false;
    setState(() => _down = true);
    if (widget.onHold != null) {
      _timer = Timer(Duration(milliseconds: widget.holdMs), () {
        if (_pointer == null) return;
        if (widget.onHold!()) {
          _consumed = true;
          HapticFeedback.heavyImpact();
          setState(() => _down = false);
        }
      });
    }
  }

  void _end(PointerEvent e, {required bool fire}) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    _timer?.cancel();
    _timer = null;
    if (fire && !_consumed && widget.enabled) widget.onTap();
    if (mounted) setState(() => _down = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = min(78.0, MediaQuery.sizeOf(context).width / 4.6);
    final bg = widget.primary
        ? null
        : widget.subtle
            ? Colors.transparent
            : (_down ? C.surface3 : C.surface2);
    final fg = widget.enabled ? C.text : C.textMute.withValues(alpha: 0.5);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _start,
      onPointerUp: (e) => _end(e, fire: true),
      onPointerCancel: (e) => _end(e, fire: false),
      child: AnimatedScale(
        scale: _down ? 0.92 : 1,
        duration: const Duration(milliseconds: 90),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            gradient: widget.primary
                ? (widget.enabled ? C.gradient : const LinearGradient(colors: [C.surface2, C.surface2]))
                : null,
            border: widget.primary || widget.subtle ? null : Border.all(color: _down ? C.primary : C.outline, width: 1),
          ),
          alignment: Alignment.center,
          child: widget.label != null
              ? Text(widget.label!, style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w500, color: fg))
              : Icon(widget.icon, color: widget.primary && widget.enabled ? Colors.white : fg, size: size * 0.32),
        ),
      ),
    );
  }
}

class PinDots extends StatefulWidget {
  final int length;
  final int shake;
  final bool busy;
  const PinDots({super.key, required this.length, required this.shake, required this.busy});
  @override
  State<PinDots> createState() => _PinDotsState();
}

class _PinDotsState extends State<PinDots> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(PinDots old) {
    super.didUpdateWidget(old);
    if (old.shake != widget.shake) {
      HapticFeedback.vibrate();
      _a.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slots = max(kMinPin, widget.length);
    return SizedBox(
      height: 22,
      child: AnimatedBuilder(
        animation: _a,
        builder: (context, child) {
          final t = _a.value;
          final dx = sin(t * pi * 6) * 14 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: widget.busy
            ? const Center(child: SizedBox(width: 120, child: LinearProgressIndicator(minHeight: 3, borderRadius: BorderRadius.all(Radius.circular(2)))))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slots; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.symmetric(horizontal: 7),
                      width: i < widget.length ? 14 : 12,
                      height: i < widget.length ? 14 : 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: i < widget.length ? C.gradient : null,
                        border: i < widget.length ? null : Border.all(color: C.textMute, width: 1.5),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
