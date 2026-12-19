import 'package:flutter/material.dart';
import '../main.dart';
import '../state/app_controller.dart';
import 'pin_prompt.dart';
import 'theme.dart';
import 'widgets.dart';

class CreateArgs {
  final bool firstVault;
  final bool import;
  const CreateArgs({this.firstVault = false, this.import = false});
}

/// Create a vault (name → PIN → recovery image step → vault), or the import
/// screen. Prototype: nothing is created; it only moves between screens.
class CreateVaultScreen extends StatefulWidget {
  final CreateArgs args;
  const CreateVaultScreen({super.key, this.args = const CreateArgs()});
  @override
  State<CreateVaultScreen> createState() => _CreateVaultScreenState();
}

enum _Step { pickFolder, name, recovery }

class _CreateVaultScreenState extends State<CreateVaultScreen> {
  final _name = TextEditingController();
  late bool _import = widget.args.import;
  late _Step _step = _import ? _Step.pickFolder : _Step.name;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    final name = _name.text.trim().isEmpty ? 'My vault' : _name.text.trim();
    final pin = await askNewPin(context, title: 'Choose a PIN', subtitle: 'This PIN opens "$name" and nothing else');
    if (pin == null || !mounted) return;
    AppController.I.openDemoVault(name);
    setState(() => _step = _Step.recovery);
  }

  /// Replaces the whole stack, so Back from the vault cannot return here.
  void _finish() => Navigator.of(context).pushNamedAndRemoveUntil(Routes.vault, (_) => false);

  @override
  Widget build(BuildContext context) {
    final canLeave = _step != _Step.recovery;
    final title = switch (_step) {
      _Step.recovery => 'Recovery image',
      _ when _import => 'Import a vault',
      _ => widget.args.firstVault ? 'Your first vault' : 'New vault',
    };
    return PopScope(
      canPop: canLeave,
      child: Scaffold(
        appBar: AppBar(automaticallyImplyLeading: canLeave, title: Text(title)),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: switch (_step) {
              _Step.pickFolder => _pickStep(),
              _Step.name => _nameStep(),
              _Step.recovery => _recoveryStep(),
            },
          ),
        ),
      ),
    );
  }

  Widget _pickStep() => ListView(
        key: const ValueKey('pick'),
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.drive_folder_upload_outlined, size: 56, color: C.primaryBright),
          const SizedBox(height: 16),
          const Text('Import an exported vault', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Text(
            'Choose a vault folder exported from D-Vault. '
            'You’ll need the password set when it was exported.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.textDim, height: 1.45),
          ),
          const SizedBox(height: 26),
          GradientButton(
              label: 'Choose vault folder', icon: Icons.folder_open_rounded, onPressed: () => comingSoon(context, 'Vault import')),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() {
              _import = false;
              _step = _Step.name;
            }),
            child: const Text('Create a new empty vault instead'),
          ),
        ],
      );

  Widget _nameStep() => ListView(
        key: const ValueKey('name'),
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Name your vault', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Only shown inside the vault.', style: TextStyle(color: C.textDim)),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: AppController.maxNameLength,
            textCapitalization: TextCapitalization.sentences,
            enableIMEPersonalizedLearning: false,
            decoration: const InputDecoration(hintText: 'e.g. Personal, Work, Travel', counterText: ''),
            onSubmitted: (_) => _continue(),
          ),
          const SizedBox(height: 18),
          const _InfoTile(icon: Icons.enhanced_encryption_outlined, text: 'Photos, files, notes and even file names are encrypted'),
          const _InfoTile(icon: Icons.phonelink_lock_rounded, text: 'Locked to your PIN and to this phone'),
          const _InfoTile(icon: Icons.visibility_off_outlined, text: 'Nothing shows that this vault exists until it’s unlocked'),
          const SizedBox(height: 28),
          GradientButton(label: 'Continue', onPressed: _continue),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() {
              _import = true;
              _step = _Step.pickFolder;
            }),
            child: const Text('Import an exported vault instead'),
          ),
        ],
      );

  Widget _recoveryStep() => ListView(
        key: const ValueKey('recovery'),
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.image_search_rounded, size: 56, color: C.primaryBright),
          const SizedBox(height: 16),
          const Text('Create a recovery image?', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(
            'A normal-looking picture that opens this vault if you forget the PIN: '
            'hold ${AppController.I.holdKey(HoldAction.recovery)} on the lock screen and pick it. '
            'It works only on this phone and stops working if you change the PIN.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: C.textDim, height: 1.45),
          ),
          const SizedBox(height: 26),
          GradientButton(
              label: 'Generate artwork', icon: Icons.auto_awesome_rounded, onPressed: () => comingSoon(context, 'Recovery images')),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => comingSoon(context, 'Recovery images'),
            icon: const Icon(Icons.photo_outlined),
            label: const Text('Use one of my photos'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: _finish, child: const Text('Skip for now')),
        ],
      );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoTile({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: C.primaryBright),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: C.textDim, height: 1.35))),
        ]),
      );
}
