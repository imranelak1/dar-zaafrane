// Thème « Majorelle » : le mur bleu du jardin encadre chaque écran,
// le citron marque la sélection, le vert cactus porte les notes.

import 'package:material_ui/material_ui.dart';

import 'brand.dart';

const _font = 'Alexandria';

abstract final class Palette {
  static const majorelle = Color(0xFF3445A8);
  static const majorelleDeep = Color(0xFF1E2766);
  static const majorelleTint = Color(0xFFE3E7FA);
  static const lemon = Color(0xFFF4C430);
  static const lemonTint = Color(0xFFFDF1C7);
  static const cactus = Color(0xFF2F6B45);
  static const ink = Color(0xFF16193A);
  static const mute = Color(0xFF4D5275);
  static const ground = Color(0xFFF4F6FB);
  static const hairline = Color(0xFFDDE1EE);
}

final _light = ColorScheme(
  brightness: Brightness.light,
  primary: Palette.majorelle,
  onPrimary: Colors.white,
  primaryContainer: Palette.majorelleTint,
  onPrimaryContainer: Palette.majorelleDeep,
  secondary: Palette.lemon,
  onSecondary: Palette.ink,
  secondaryContainer: Palette.lemonTint,
  onSecondaryContainer: const Color(0xFF4A3800),
  tertiary: Palette.cactus,
  onTertiary: Colors.white,
  tertiaryContainer: const Color(0xFFD4EBDC),
  onTertiaryContainer: const Color(0xFF0E3A20),
  error: const Color(0xFFB3261E),
  onError: Colors.white,
  errorContainer: const Color(0xFFF9DEDC),
  onErrorContainer: const Color(0xFF410E0B),
  surface: Palette.ground,
  onSurface: Palette.ink,
  onSurfaceVariant: Palette.mute,
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Colors.white,
  surfaceContainer: const Color(0xFFEEF1F8),
  surfaceContainerHigh: const Color(0xFFE8EBF4),
  surfaceContainerHighest: const Color(0xFFE1E5F0),
  outline: const Color(0xFF7D82A3),
  outlineVariant: Palette.hairline,
  inverseSurface: Palette.ink,
  onInverseSurface: const Color(0xFFF1F2FA),
  inversePrimary: const Color(0xFFB8C1FF),
  shadow: Colors.black,
  scrim: Colors.black,
);

final _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: const Color(0xFFB8C1FF),
  onPrimary: const Color(0xFF101749),
  primaryContainer: const Color(0xFF2B3790),
  onPrimaryContainer: const Color(0xFFE3E7FA),
  secondary: Palette.lemon,
  onSecondary: Palette.ink,
  secondaryContainer: const Color(0xFF5A4500),
  onSecondaryContainer: Palette.lemonTint,
  tertiary: const Color(0xFF7FCB98),
  onTertiary: const Color(0xFF00391B),
  tertiaryContainer: const Color(0xFF16522F),
  onTertiaryContainer: const Color(0xFFD4EBDC),
  error: const Color(0xFFF2B8B5),
  onError: const Color(0xFF601410),
  errorContainer: const Color(0xFF8C1D18),
  onErrorContainer: const Color(0xFFF9DEDC),
  surface: const Color(0xFF0F1230),
  onSurface: const Color(0xFFE9EBF8),
  onSurfaceVariant: const Color(0xFFB1B5D8),
  surfaceContainerLowest: const Color(0xFF0B0D25),
  surfaceContainerLow: const Color(0xFF171B40),
  surfaceContainer: const Color(0xFF1B1F46),
  surfaceContainerHigh: const Color(0xFF22274F),
  surfaceContainerHighest: const Color(0xFF2A2F5C),
  outline: const Color(0xFF8A8FB5),
  outlineVariant: const Color(0xFF2E335E),
  inverseSurface: const Color(0xFFE9EBF8),
  onInverseSurface: Palette.ink,
  inversePrimary: Palette.majorelle,
  shadow: Colors.black,
  scrim: Colors.black,
);

const _lightBrand = Brand(
  shell: Palette.majorelle,
  onShell: Colors.white,
  onShellMuted: Color(0xFFD3D8F5),
  accent: Palette.lemon,
  onAccent: Palette.ink,
  hairline: Palette.hairline,
  card: Colors.white,
  star: Palette.cactus,
  recue: Color(0xFF7D88D6),
  preparation: Color(0xFFC0603A),
  livraison: Palette.majorelle,
  livree: Palette.cactus,
  pending: Color(0xFFB9BFD9),
  wallTile: Color(0xFF3B4EB6),
  wallJoint: Color(0xFF2B3A94),
  friezeGround: Color(0xFFFBFBF8),
  friezeA: Palette.majorelle,
  friezeB: Palette.cactus,
  friezeC: Color(0xFF2B3A94),
);

const _darkBrand = Brand(
  shell: Palette.majorelleDeep,
  onShell: Colors.white,
  onShellMuted: Color(0xFFB9C0EC),
  accent: Palette.lemon,
  onAccent: Palette.ink,
  hairline: Color(0xFF2E335E),
  card: Color(0xFF171B40),
  star: Color(0xFF7FCB98),
  recue: Color(0xFF9AA4EE),
  preparation: Color(0xFFE08A5F),
  livraison: Color(0xFF8E9BFF),
  livree: Color(0xFF7FCB98),
  pending: Color(0xFF4A5084),
  wallTile: Color(0xFF24307A),
  wallJoint: Color(0xFF18205A),
  friezeGround: Color(0xFF171B40),
  friezeA: Color(0xFF8E9BFF),
  friezeB: Color(0xFF7FCB98),
  friezeC: Color(0xFFB9C0EC),
);

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? _light : _dark;
  final brand = brightness == Brightness.light ? _lightBrand : _darkBrand;

  final base = ThemeData(useMaterial3: true, colorScheme: c, fontFamily: _font);
  final t = base.textTheme;
  final text = t
      .copyWith(
        displaySmall: t.displaySmall!.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          height: 1.1,
        ),
        headlineMedium: t.headlineMedium!.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        headlineSmall: t.headlineSmall!.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleLarge: t.titleLarge!.copyWith(fontWeight: FontWeight.w700),
        titleMedium: t.titleMedium!.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
        titleSmall: t.titleSmall!.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: t.bodyLarge!.copyWith(height: 1.5),
        bodyMedium: t.bodyMedium!.copyWith(height: 1.45),
        labelLarge: t.labelLarge!.copyWith(fontWeight: FontWeight.w600),
      )
      .apply(bodyColor: c.onSurface, displayColor: c.onSurface);

  final shape12 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );

  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: c.surface,
    extensions: [brand],
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: brand.shell,
      foregroundColor: brand.onShell,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge!.copyWith(
        color: brand.onShell,
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: brand.shell,
      indicatorColor: brand.accent,
      surfaceTintColor: Colors.transparent,
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? brand.onAccent
              : brand.onShellMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelMedium!.copyWith(
          fontSize: 12,
          color: s.contains(WidgetState.selected)
              ? brand.onShell
              : brand.onShellMuted,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: brand.shell,
      indicatorColor: brand.accent,
      selectedIconTheme: IconThemeData(color: brand.onAccent),
      unselectedIconTheme: IconThemeData(color: brand.onShellMuted),
      selectedLabelTextStyle: text.labelMedium!.copyWith(
        color: brand.onShell,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: text.labelMedium!.copyWith(
        color: brand.onShellMuted,
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: brand.accent,
      textColor: brand.onAccent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: text.titleSmall!.copyWith(fontWeight: FontWeight.w700),
        shape: shape12,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: shape12,
        side: BorderSide(color: c.outline),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: brand.card,
      selectedColor: brand.accent,
      checkmarkColor: brand.onAccent,
      side: WidgetStateBorderSide.resolveWith(
        (s) => BorderSide(
          color: s.contains(WidgetState.selected)
              ? brand.accent
              : c.outlineVariant,
        ),
      ),
      labelStyle: text.labelLarge!.copyWith(color: c.onSurface),
      secondaryLabelStyle: text.labelLarge!.copyWith(
        color: brand.onAccent,
        fontWeight: FontWeight.w700,
      ),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: brand.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    cardTheme: CardThemeData(
      color: brand.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: brand.hairline),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: brand.hairline,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.inverseSurface,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.onInverseSurface),
      actionTextColor: brand.accent,
      shape: shape12,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: brand.accent,
        selectedForegroundColor: brand.onAccent,
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primary,
      selectionColor: brand.accent.withValues(alpha: .45),
      selectionHandleColor: c.primary,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.primary.withValues(alpha: .45)),
      radius: const Radius.circular(8),
    ),
  );
}
