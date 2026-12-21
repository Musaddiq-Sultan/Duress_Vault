import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Palette derived from the D-Vault logo: deep navy with a lavender-to-violet mark.
class C {
  static const bg = Color(0xFF050B2E);
  static const surface = Color(0xFF0B1442);
  static const surface2 = Color(0xFF111C52);
  static const surface3 = Color(0xFF1A2663);
  static const outline = Color(0xFF233070);
  static const primary = Color(0xFF8A63E8);
  static const primaryBright = Color(0xFFB794F9);
  static const accent = Color(0xFFC4A8FF);
  static const text = Color(0xFFEEF0FF);
  static const textDim = Color(0xFFAEB4D8);
  static const textMute = Color(0xFF6E78A8);
  static const danger = Color(0xFFF43F5E);
  static const success = Color(0xFF34D399);
  static const warn = Color(0xFFFBBF24);
  static const glow = Color(0xFF1B1F6B);

  /// Same direction as the logo: light lavender bottom-left to deep violet top-right.
  static const gradient = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFF9F7CF3), Color(0xFF6A43D6)],
  );
}

class _FastFadeTransitions extends PageTransitionsBuilder {
  const _FastFadeTransitions();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final a = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(a),
        child: child,
      ),
    );
  }
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: C.primary,
    onPrimary: Colors.white,
    secondary: C.accent,
    onSecondary: Colors.white,
    surface: C.surface,
    onSurface: C.text,
    surfaceContainerLowest: C.bg,
    surfaceContainerLow: C.surface,
    surfaceContainer: C.surface2,
    surfaceContainerHigh: C.surface3,
    surfaceContainerHighest: C.surface3,
    outline: C.outline,
    outlineVariant: C.outline,
    error: C.danger,
    onSurfaceVariant: C.textDim,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.dark);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _FastFadeTransitions(),
    }),
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(color: C.text, fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.2),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: C.bg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    ),
    textTheme: base.textTheme.apply(bodyColor: C.text, displayColor: C.text),
    cardTheme: CardThemeData(
      color: C.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: C.outline)),
    ),
    dividerTheme: const DividerThemeData(color: C.outline, thickness: 1, space: 1),
    listTileTheme: const ListTileThemeData(
      iconColor: C.primaryBright,
      textColor: C.text,
      subtitleTextStyle: TextStyle(color: C.textMute, fontSize: 13),
      contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.surface2,
      hintStyle: const TextStyle(color: C.textMute),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.primary, width: 1.5)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        foregroundColor: C.text,
        side: const BorderSide(color: C.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: C.primaryBright)),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: C.outline,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.surface3,
      contentTextStyle: const TextStyle(color: C.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: C.primary.withValues(alpha: 0.22),
      height: 66,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? C.text : C.textMute,
          )),
      iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? C.primaryBright : C.textMute)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : C.textMute),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? C.primary : C.surface3),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: C.primaryBright, linearTrackColor: C.surface3),
    popupMenuTheme: PopupMenuThemeData(
      color: C.surface2,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
