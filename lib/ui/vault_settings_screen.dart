import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import 'theme.dart';
import 'widgets.dart';

/// Vault settings layout. Every action here is "coming soon".
class VaultSettingsScreen extends StatelessWidget {
  const VaultSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppController.I;
    return Scaffold(
      appBar: AppBar(title: const Text('Vault settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                  colors: [Color(app.vaultColor).withValues(alpha: 0.35), C.surface], begin: Alignment.topLeft, end: Alignment.bottomRight),
              border: Border.all(color: C.outline),
            ),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: Color(app.vaultColor), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.lock_open_rounded, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(app.vaultName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('0 media · 0 files · 0 notes', style: TextStyle(color: C.textDim, fontSize: 13)),
                ]),
              ),
            ]),
          ),
          const SectionLabel('General'),
          SettingsGroup(children: [
            ListTile(
                leading: const IconBadge(Icons.edit_outlined),
                title: const Text('Name'),
                subtitle: Text(app.vaultName),
                onTap: () => comingSoon(context, 'Rename')),
            ListTile(
                leading: const IconBadge(Icons.password_rounded),
                title: const Text('Change PIN'),
                onTap: () => comingSoon(context, 'Change PIN')),
          ]),
          const SectionLabel('Recovery'),
          SettingsGroup(children: [
            ListTile(
              leading: const IconBadge(Icons.image_search_rounded, color: C.warn),
              title: const Text('Recovery image'),
              subtitle: const Text('Off · a forgotten PIN can’t be recovered'),
              onTap: () => comingSoon(context, 'Recovery images'),
            ),
          ]),
          const SectionLabel('Transfer'),
          SettingsGroup(children: [
            ListTile(
              leading: const IconBadge(Icons.drive_file_move_outline),
              title: const Text('Export encrypted vault'),
              subtitle: const Text('Encrypted copy for another phone or a computer'),
              onTap: () => comingSoon(context, 'Vault export'),
            ),
          ]),
          const SectionLabel('Danger zone'),
          SettingsGroup(children: [
            ListTile(
              leading: const IconBadge(Icons.delete_forever_rounded, color: C.danger),
              title: const Text('Delete this vault', style: TextStyle(color: C.danger)),
              onTap: () => comingSoon(context, 'Delete vault'),
            ),
          ]),
        ],
      ),
    );
  }
}
