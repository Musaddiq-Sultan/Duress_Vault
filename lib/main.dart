import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'state/app_controller.dart';
import 'ui/create_vault_screen.dart';
import 'ui/lock_screen.dart';
import 'ui/onboarding_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/theme.dart';
import 'ui/vault_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class Routes {
  static const lock = 'lock';
  static const onboarding = 'onboarding';
  static const vault = 'vault';
  static const create = 'create';
  static const settings = 'settings';
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: C.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  AppController.I.onLockRequested = () => navigatorKey.currentState?.pushNamedAndRemoveUntil(Routes.lock, (_) => false);
  runApp(const DVaultPrototype());
}

class DVaultPrototype extends StatelessWidget {
  const DVaultPrototype({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'D-Vault',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      navigatorKey: navigatorKey,
      // Nothing is stored, so every launch starts with the setup wizard.
      initialRoute: AppController.I.onboarded ? Routes.lock : Routes.onboarding,
      onGenerateRoute: (s) {
        final Widget page = switch (s.name) {
          Routes.onboarding => const OnboardingScreen(),
          Routes.vault => const VaultScreen(),
          Routes.create => CreateVaultScreen(args: s.arguments is CreateArgs ? s.arguments as CreateArgs : const CreateArgs()),
          Routes.settings => const SettingsScreen(),
          _ => const LockScreen(),
        };
        return MaterialPageRoute(builder: (_) => page, settings: s);
      },
    );
  }
}
