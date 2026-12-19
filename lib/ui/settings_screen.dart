import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'setup_widgets.dart';
import 'theme.dart';
import 'widgets.dart';

/// App settings, opened by holding the settings digit on the lock screen.
/// Only "Secret shortcuts" works in this prototype; the rest is coming soon.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _autoLockLabel(int s) => switch (s) {
        0 => 'As soon as you leave the app',
        30 => 'After 30 seconds',
        60 => 'After 1 minute',
        _ => 'After ${s ~/ 60} minutes',
      };

  @override
  Widget build(BuildContext context) {
    final app = AppController.I;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          const SectionLabel('Duress & wipe'),
          const DuressGroup(),
          const SectionLabel('Protection'),
          const ProtectionGroup(),
          const SectionLabel('Lock'),
          SettingsGroup(children: [
            ListTile(
              leading: const IconBadge(Icons.timer_outlined),
              title: const Text('Auto-lock'),
              subtitle: Text(_autoLockLabel(app.autoLockSeconds)),
              onTap: () => comingSoon(context, 'Auto-lock'),
            ),
            SwitchListTile(
              secondary: const IconBadge(Icons.shuffle_rounded),
              title: const Text('Scramble keypad'),
              subtitle: const Text('Numbers change places each time'),
              value: app.scramble,
              onChanged: (_) => comingSoon(context, 'Scramble keypad'),
            ),
          ]),
          const SectionLabel('Secret shortcuts'),
          const HoldKeysGroup(),
          const SectionLabel('Disguise'),
          SettingsGroup(children: [
            ListTile(
              leading: const IconBadge(Icons.theater_comedy_outlined),
              title: const Text('App icon & name'),
              subtitle: const Text('D-Vault'),
              onTap: () => comingSoon(context, 'App disguise'),
            ),
          ]),
          const SectionLabel('Danger zone'),
          SettingsGroup(children: [
            ListTile(
              leading: const IconBadge(Icons.delete_sweep_rounded, color: C.danger),
              title: const Text('Erase everything now', style: TextStyle(color: C.danger)),
              subtitle: const Text('Erases every vault. Settings are kept'),
              onTap: () => comingSoon(context, 'Erase everything'),
            ),
          ]),
          const SectionLabel('About'),
          const SettingsGroup(children: [
            ListTile(
              leading: IconBadge(Icons.verified_user_outlined),
              title: Text('D-Vault 1.0.0 (prototype)'),
              subtitle: Text('Front-end preview. Most features are coming soon.'),
            ),
          ]),
        ],
      ),
    );
  }
}
