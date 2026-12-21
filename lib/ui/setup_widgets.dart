import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'theme.dart';
import 'widgets.dart';

// Settings blocks shared by the setup wizard and the settings screen. Each one
// rebuilds itself from AppController, so hosts don't need to manage state.

/// Duress PIN: set / change / remove, plus what it shows afterwards.
class DuressGroup extends StatelessWidget {
  final bool showWipeAfter;
  const DuressGroup({super.key, this.showWipeAfter = true});

  @override
  Widget build(BuildContext context) {
    final app = AppController.I;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => SettingsGroup(
        children: [
          ListTile(
            leading: IconBadge(Icons.local_fire_department_rounded, color: app.hasDuress ? C.success : C.textMute),
            title: const Text('Duress PIN'),
            subtitle: Text(app.hasDuress ? 'Active' : 'Not set · optional'),
            trailing: const Icon(Icons.chevron_right_rounded, color: C.textMute),
            onTap: () => comingSoon(context, 'Duress PIN'),
          ),
          ListTile(
            leading: const IconBadge(Icons.visibility_off_outlined),
            title: const Text('After the duress PIN'),
            subtitle: Text(app.duressMode == DuressMode.decoy ? 'Open an empty vault' : 'Show “Incorrect PIN”'),
            onTap: () => comingSoon(context, 'Duress PIN'),
          ),
          if (showWipeAfter)
            ListTile(
              leading: const IconBadge(Icons.gpp_maybe_outlined),
              title: const Text('Erase after failed attempts'),
              subtitle: Text(app.wipeAfter == 0 ? 'Off' : 'After ${app.wipeAfter} wrong PINs'),
              onTap: () => comingSoon(context, 'Erase after failed attempts'),
            ),
        ],
      ),
    );
  }
}

/// Screenshot blocking and the optional device-admin uninstall guard.
class ProtectionGroup extends StatelessWidget {
  const ProtectionGroup({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppController.I;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => SettingsGroup(
        children: [
          SwitchListTile(
            secondary: const IconBadge(Icons.screenshot_monitor_outlined),
            title: const Text('Block screenshots'),
            subtitle: const Text('Also hides the app’s preview in recent apps'),
            value: app.screenSecure,
            onChanged: (_) => comingSoon(context, 'Block screenshots'),
          ),
          SwitchListTile(
            secondary: const IconBadge(Icons.admin_panel_settings_outlined),
            title: const Text('Uninstall protection'),
            subtitle: const Text('Blocks uninstalling or clearing its data until turned off'),
            value: app.adminActive,
            onChanged: (_) => comingSoon(context, 'Uninstall protection'),
          ),
        ],
      ),
    );
  }
}

/// The hidden shortcuts: action, icon, label.
const holdActions = [
  (HoldAction.newVault, Icons.add_box_outlined, 'New vault'),
  (HoldAction.settings, Icons.settings_outlined, 'Settings'),
  (HoldAction.recovery, Icons.image_search_rounded, 'Recovery image'),
];

String holdSeconds(int ms) => '${(ms / 1000).toStringAsFixed(ms % 1000 == 0 ? 0 : 1)} s';

/// The secret shortcuts (hold a number on D-Vault's lock screen). Tapping a row
/// changes its number; with [readOnly] it is just a reminder.
class HoldKeysGroup extends StatelessWidget {
  final bool readOnly;
  const HoldKeysGroup({super.key, this.readOnly = false});

  @override
  Widget build(BuildContext context) {
    final app = AppController.I;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => SettingsGroup(children: [
        for (final (a, icon, label) in holdActions)
          ListTile(
            leading: IconBadge(icon),
            title: Text(label),
            trailing: readOnly ? _HoldKey(app.holdKey(a)) : _SelectChip('${app.holdKey(a)}'),
            onTap: readOnly ? null : () => pickHoldDigit(context, a, label),
          ),
        if (!readOnly)
          ListTile(
            leading: const IconBadge(Icons.timer_outlined),
            title: const Text('Hold time'),
            trailing: _SelectChip(holdSeconds(app.holdMs)),
            onTap: () async {
              final v = await pickOption<int>(context, 'Hold time', [for (final ms in [1000, 1500, 2500, 4000]) (ms, holdSeconds(ms))], app.holdMs);
              if (v != null) app.setHoldMs(v);
            },
          ),
      ]),
    );
  }
}

/// "Hold [1]": how a shortcut is used, for the read-only list.
class _HoldKey extends StatelessWidget {
  final int digit;
  const _HoldKey(this.digit);
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        const Text('Hold', style: TextStyle(color: C.textDim, fontWeight: FontWeight.w600)),
        const SizedBox(width: 10),
        KeyCap(digit),
      ]);
}

/// A tinted value with a drop-down arrow: the usual sign of "tap to choose",
/// so new users see the shortcut numbers can be changed.
class _SelectChip extends StatelessWidget {
  final String value;
  const _SelectChip(this.value);
  @override
  Widget build(BuildContext context) => Container(
        height: 34,
        padding: const EdgeInsets.only(left: 12, right: 6),
        decoration: BoxDecoration(
          color: C.primary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: C.primary.withValues(alpha: 0.55)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.primaryBright)),
          const SizedBox(width: 2),
          const Icon(Icons.expand_more_rounded, size: 20, color: C.primaryBright),
        ]),
      );
}

/// A digit drawn as a small key.
class KeyCap extends StatelessWidget {
  final int digit;
  final bool selected;
  final double size;
  const KeyCap(this.digit, {super.key, this.selected = false, this.size = 34});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? C.primary : C.surface2,
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: selected ? C.primary : C.outline),
        ),
        child: Text('$digit',
            style: TextStyle(fontSize: size * 0.44, fontWeight: FontWeight.w700, color: selected ? Colors.white : C.primaryBright)),
      );
}

/// Picks the number for a shortcut. A number used by another shortcut swaps with it.
Future<void> pickHoldDigit(BuildContext context, HoldAction action, String label) async {
  final app = AppController.I;
  final current = app.holdKey(action);
  final d = await showModalBottomSheet<int>(
    context: context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text('If the number is taken, the two shortcuts swap.', style: TextStyle(color: C.textDim)),
          const SizedBox(height: 18),
          for (final row in const [
            [1, 2, 3, 4, 5],
            [6, 7, 8, 9, 0],
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (final n in row)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(c, n),
                    child: KeyCap(n, size: 48, selected: n == current),
                  ),
              ]),
            ),
        ]),
      ),
    ),
  );
  if (d != null && d != current) app.setHoldKey(action, d);
}
