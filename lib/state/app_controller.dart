import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Hidden lock-screen shortcuts, opened by holding a digit on the keypad.
enum HoldAction { settings, newVault, recovery }

/// What the duress PIN would show. Display only in this prototype.
enum DuressMode { decoy, wrongPin }

/// Prototype app state. Front end only: everything lives in memory and nothing
/// is stored, encrypted or checked. The one working feature is hold-key
/// navigation (which digit opens which screen, and for how long to hold it).
class AppController extends ChangeNotifier {
  AppController._();
  static final AppController I = AppController._();

  /// Called by the UI layer to return to the lock screen.
  VoidCallback? onLockRequested;

  // ------------------------------------------------------------ hold keys

  final Map<HoldAction, int> _holdKeys = {
    HoldAction.newVault: 1,
    HoldAction.settings: 2,
    HoldAction.recovery: 3,
  };
  int _holdMs = 1500;

  int holdKey(HoldAction a) => _holdKeys[a]!;
  int get holdMs => _holdMs;

  HoldAction? actionForDigit(int d) {
    for (final e in _holdKeys.entries) {
      if (e.value == d) return e.key;
    }
    return null;
  }

  /// Assigns a digit; if another shortcut owns it, the two swap.
  void setHoldKey(HoldAction a, int digit) {
    final other = actionForDigit(digit);
    if (other != null && other != a) _holdKeys[other] = _holdKeys[a]!;
    _holdKeys[a] = digit;
    notifyListeners();
  }

  void setHoldMs(int ms) {
    _holdMs = ms;
    notifyListeners();
  }

  // ------------------------------------------------- display-only settings

  bool get scramble => false;
  int get autoLockSeconds => 300;
  int get wipeAfter => 0;
  bool get hasDuress => false;
  DuressMode get duressMode => DuressMode.decoy;
  bool get screenSecure => true;
  bool get adminActive => false;

  // ------------------------------------------------------------ demo vault

  static const vaultColors = [0xFF8A63E8, 0xFF4F7CF7, 0xFF14B8A6, 0xFFF59E0B, 0xFFEC4899, 0xFFF43F5E];
  static const maxNameLength = 40;

  bool onboarded = false;
  String vaultName = 'My vault';
  int vaultColor = vaultColors.first;

  /// "Creates" a vault: only remembers its name so the vault screen can show it.
  void openDemoVault(String name) {
    vaultName = name.trim().isEmpty ? 'My vault' : name.trim();
    onboarded = true;
    notifyListeners();
  }

  void lock() => onLockRequested?.call();

  void exitApp() => SystemNavigator.pop();
}
