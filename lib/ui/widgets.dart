import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'theme.dart';

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 72});
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(size * 0.28);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: r,
        border: Border.all(color: C.primary.withValues(alpha: 0.35)),
        boxShadow: [BoxShadow(color: C.primary.withValues(alpha: 0.28), blurRadius: size * 0.45, offset: Offset(0, size * 0.1))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Image.asset('assets/logo.png', width: size, height: size, cacheWidth: (size * 3).round(), filterQuality: FilterQuality.medium),
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy;
  const GradientButton({super.key, required this.label, this.icon, this.onPressed, this.busy = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled ? 1 : 0.5,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: C.gradient, borderRadius: BorderRadius.circular(16)),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onPressed : null,
            child: SizedBox(
              height: 54,
              child: Center(
                child: busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 10)],
                        Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                      ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 22, 6, 10),
        child: Text(text.toUpperCase(),
            style: const TextStyle(color: C.textMute, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
      );
}

class SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const SettingsGroup({super.key, required this.children});
  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(const Divider(indent: 58));
      items.add(children[i]);
    }
    return Card(clipBehavior: Clip.antiAlias, child: Column(children: items));
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const IconBadge(this.icon, {super.key, this.color = C.primaryBright});
  @override
  Widget build(BuildContext context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, color: color, size: 20),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, required this.subtitle, this.action});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(36),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(color: C.surface2, borderRadius: BorderRadius.circular(26), border: Border.all(color: C.outline)),
              child: Icon(icon, size: 38, color: C.primaryBright),
            ),
            const SizedBox(height: 20),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: C.textMute, height: 1.4)),
            if (action != null) ...[const SizedBox(height: 22), action!],
          ]),
        ),
      );
}

void toast(BuildContext context, String msg, {bool error = false}) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Row(children: [
      Icon(error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
          color: error ? C.danger : C.success, size: 20),
      const SizedBox(width: 12),
      Expanded(child: Text(msg)),
    ]),
    duration: const Duration(milliseconds: 2600),
  ));
}

/// A short neutral hint at the bottom of the screen.
void hint(BuildContext context, String msg) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
}

/// A message the user should read (more than a toast), with a single OK.
Future<void> inform(BuildContext context, {required String title, required String message}) => showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message, style: const TextStyle(color: C.textDim, height: 1.4)),
        actions: [FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(90, 44)), onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );

/// Shown for every feature that is not built yet in this prototype.
void comingSoon(BuildContext context, [String? feature]) =>
    hint(context, feature == null ? 'Coming soon' : '$feature: coming soon');

/// Root screens (lock screen, open vault, first setup page): back once shows a
/// hint, back again within 2 seconds closes the app. [onBack] can handle the
/// press first (e.g. leave selection mode) by returning true.
class ExitOnDoubleBack extends StatefulWidget {
  final Widget child;
  final bool Function()? onBack;
  const ExitOnDoubleBack({super.key, required this.child, this.onBack});
  @override
  State<ExitOnDoubleBack> createState() => _ExitOnDoubleBackState();
}

class _ExitOnDoubleBackState extends State<ExitOnDoubleBack> {
  DateTime? _last;

  void _back() {
    if (widget.onBack?.call() ?? false) return;
    final now = DateTime.now();
    if (_last == null || now.difference(_last!) > const Duration(seconds: 2)) {
      _last = now;
      hint(context, 'Press back again to close');
      return;
    }
    _last = null;
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    AppController.I.exitApp();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: widget.child,
      );
}

Future<bool> confirm(BuildContext context,
    {required String title, required String message, String ok = 'Confirm', String cancel = 'Cancel', bool danger = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(message, style: const TextStyle(color: C.textDim, height: 1.4)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(cancel)),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: C.danger, minimumSize: const Size(90, 44)) : FilledButton.styleFrom(minimumSize: const Size(90, 44)),
          onPressed: () => Navigator.pop(c, true),
          child: Text(ok),
        ),
      ],
    ),
  );
  return r ?? false;
}

String formatBytes(int b) {
  if (b < 1024) return '$b B';
  const u = ['KB', 'MB', 'GB', 'TB'];
  double v = b / 1024;
  var i = 0;
  while (v >= 1024 && i < u.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(v < 10 ? 1 : 0)} ${u[i]}';
}

String formatDuration(int ms) {
  final s = ms ~/ 1000;
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = s % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '$m:${two(sec)}';
}

String formatDate(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

/// Bottom sheet with a list of options; returns the chosen value.
Future<T?> pickOption<T>(BuildContext context, String title, List<(T, String)> options, T? current, {String? note}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.8),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
              ),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                  child: Text(note, style: const TextStyle(color: C.textDim, height: 1.4)),
                ),
              for (final (v, label) in options)
                ListTile(
                  title: Text(label),
                  trailing: v == current ? const Icon(Icons.check_circle_rounded, color: C.primaryBright) : null,
                  onTap: () => Navigator.pop(c, v),
                ),
              const SizedBox(height: 8),
            ]),
          ),
        ),
      ),
    );
