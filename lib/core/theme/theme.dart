import "package:flutter/material.dart";

class MaterialTheme {
  const MaterialTheme();

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff2b638b),
      surfaceTint: Color(0xff2b638b),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xffcce5ff),
      onPrimaryContainer: Color(0xff054b72),
      secondary: Color(0xff226487),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xffc7e7ff),
      onSecondaryContainer: Color(0xff004c6c),
      tertiary: Color(0xff006b5f),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff9ef2e3),
      onTertiaryContainer: Color(0xff005047),
      error: Color(0xffba1a1a),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffffdad6),
      onErrorContainer: Color(0xff93000a),
      surface: Color(0xfff6fafe),
      onSurface: Color(0xff181c20),
      onSurfaceVariant: Color(0xff42474e),
      outline: Color(0xff72777f),
      outlineVariant: Color(0xffc2c7cf),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff2d3135),
      inversePrimary: Color(0xff98ccf9),
      primaryFixed: Color(0xffcce5ff),
      onPrimaryFixed: Color(0xff001e31),
      primaryFixedDim: Color(0xff98ccf9),
      onPrimaryFixedVariant: Color(0xff054b72),
      secondaryFixed: Color(0xffc7e7ff),
      onSecondaryFixed: Color(0xff001e2e),
      secondaryFixedDim: Color(0xff92cef6),
      onSecondaryFixedVariant: Color(0xff004c6c),
      tertiaryFixed: Color(0xff9ef2e3),
      onTertiaryFixed: Color(0xff00201c),
      tertiaryFixedDim: Color(0xff82d5c7),
      onTertiaryFixedVariant: Color(0xff005047),
      surfaceDim: Color(0xffd7dadf),
      surfaceBright: Color(0xfff6fafe),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff1f4f9),
      surfaceContainer: Color(0xffebeef3),
      surfaceContainerHigh: Color(0xffe5e8ed),
      surfaceContainerHighest: Color(0xffdfe3e7),
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme lightMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff003959),
      surfaceTint: Color(0xff2b638b),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff3c729a),
      onPrimaryContainer: Color(0xffffffff),
      secondary: Color(0xff003a54),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff347397),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff003e37),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff1e7a6e),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff740006),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffcf2c27),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfff6fafe),
      onSurface: Color(0xff0d1215),
      onSurfaceVariant: Color(0xff31373d),
      outline: Color(0xff4e535a),
      outlineVariant: Color(0xff686d74),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff2d3135),
      inversePrimary: Color(0xff98ccf9),
      primaryFixed: Color(0xff3c729a),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff1f5981),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff347397),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff125a7d),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xff1e7a6e),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff006055),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffc3c7cb),
      surfaceBright: Color(0xfff6fafe),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff1f4f9),
      surfaceContainer: Color(0xffe5e8ed),
      surfaceContainerHigh: Color(0xffdadde2),
      surfaceContainerHighest: Color(0xffced2d7),
    );
  }

  ThemeData lightMediumContrast() {
    return theme(lightMediumContrastScheme());
  }

  static ColorScheme lightHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff002f4a),
      surfaceTint: Color(0xff2b638b),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff0b4d74),
      onPrimaryContainer: Color(0xffffffff),
      secondary: Color(0xff003046),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff004e6f),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff00332c),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff00534a),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff600004),
      onError: Color(0xffffffff),
      errorContainer: Color(0xff98000a),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfff6fafe),
      onSurface: Color(0xff000000),
      onSurfaceVariant: Color(0xff000000),
      outline: Color(0xff272d33),
      outlineVariant: Color(0xff444a50),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff2d3135),
      inversePrimary: Color(0xff98ccf9),
      primaryFixed: Color(0xff0b4d74),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff003654),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff004e6f),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff00374f),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xff00534a),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff003a33),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffb5b9be),
      surfaceBright: Color(0xfff6fafe),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xffeef1f6),
      surfaceContainer: Color(0xffdfe3e7),
      surfaceContainerHigh: Color(0xffd1d5d9),
      surfaceContainerHighest: Color(0xffc3c7cb),
    );
  }

  ThemeData lightHighContrast() {
    return theme(lightHighContrastScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xff98ccf9),
      surfaceTint: Color(0xff98ccf9),
      onPrimary: Color(0xff003351),
      primaryContainer: Color(0xff054b72),
      onPrimaryContainer: Color(0xffcce5ff),
      secondary: Color(0xff92cef6),
      onSecondary: Color(0xff00344c),
      secondaryContainer: Color(0xff004c6c),
      onSecondaryContainer: Color(0xffc7e7ff),
      tertiary: Color(0xff82d5c7),
      onTertiary: Color(0xff003731),
      tertiaryContainer: Color(0xff005047),
      onTertiaryContainer: Color(0xff9ef2e3),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: Color(0xff101417),
      onSurface: Color(0xffdfe3e7),
      onSurfaceVariant: Color(0xffc2c7cf),
      outline: Color(0xff8c9198),
      outlineVariant: Color(0xff42474e),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffdfe3e7),
      inversePrimary: Color(0xff2b638b),
      primaryFixed: Color(0xffcce5ff),
      onPrimaryFixed: Color(0xff001e31),
      primaryFixedDim: Color(0xff98ccf9),
      onPrimaryFixedVariant: Color(0xff054b72),
      secondaryFixed: Color(0xffc7e7ff),
      onSecondaryFixed: Color(0xff001e2e),
      secondaryFixedDim: Color(0xff92cef6),
      onSecondaryFixedVariant: Color(0xff004c6c),
      tertiaryFixed: Color(0xff9ef2e3),
      onTertiaryFixed: Color(0xff00201c),
      tertiaryFixedDim: Color(0xff82d5c7),
      onTertiaryFixedVariant: Color(0xff005047),
      surfaceDim: Color(0xff101417),
      surfaceBright: Color(0xff353a3d),
      surfaceContainerLowest: Color(0xff0a0f12),
      surfaceContainerLow: Color(0xff181c20),
      surfaceContainer: Color(0xff1c2024),
      surfaceContainerHigh: Color(0xff262a2e),
      surfaceContainerHighest: Color(0xff313539),
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

  static ColorScheme darkMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffc0e0ff),
      surfaceTint: Color(0xff98ccf9),
      onPrimary: Color(0xff002840),
      primaryContainer: Color(0xff6296c0),
      onPrimaryContainer: Color(0xff000000),
      secondary: Color(0xffb9e2ff),
      onSecondary: Color(0xff00293c),
      secondaryContainer: Color(0xff5c97bd),
      onSecondaryContainer: Color(0xff000000),
      tertiary: Color(0xff98ecdd),
      onTertiary: Color(0xff002b26),
      tertiaryContainer: Color(0xff4b9e91),
      onTertiaryContainer: Color(0xff000000),
      error: Color(0xffffd2cc),
      onError: Color(0xff540003),
      errorContainer: Color(0xffff5449),
      onErrorContainer: Color(0xff000000),
      surface: Color(0xff101417),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffd8dde5),
      outline: Color(0xffadb2ba),
      outlineVariant: Color(0xff8c9198),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffdfe3e7),
      inversePrimary: Color(0xff084c73),
      primaryFixed: Color(0xffcce5ff),
      onPrimaryFixed: Color(0xff001321),
      primaryFixedDim: Color(0xff98ccf9),
      onPrimaryFixedVariant: Color(0xff003959),
      secondaryFixed: Color(0xffc7e7ff),
      onSecondaryFixed: Color(0xff00131f),
      secondaryFixedDim: Color(0xff92cef6),
      onSecondaryFixedVariant: Color(0xff003a54),
      tertiaryFixed: Color(0xff9ef2e3),
      onTertiaryFixed: Color(0xff001511),
      tertiaryFixedDim: Color(0xff82d5c7),
      onTertiaryFixedVariant: Color(0xff003e37),
      surfaceDim: Color(0xff101417),
      surfaceBright: Color(0xff414549),
      surfaceContainerLowest: Color(0xff05080b),
      surfaceContainerLow: Color(0xff1a1e22),
      surfaceContainer: Color(0xff24282c),
      surfaceContainerHigh: Color(0xff2f3337),
      surfaceContainerHighest: Color(0xff3a3e42),
    );
  }

  ThemeData darkMediumContrast() {
    return theme(darkMediumContrastScheme());
  }

  static ColorScheme darkHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffe6f1ff),
      surfaceTint: Color(0xff98ccf9),
      onPrimary: Color(0xff000000),
      primaryContainer: Color(0xff94c8f5),
      onPrimaryContainer: Color(0xff000c18),
      secondary: Color(0xffe3f2ff),
      onSecondary: Color(0xff000000),
      secondaryContainer: Color(0xff8ecaf1),
      onSecondaryContainer: Color(0xff000d16),
      tertiary: Color(0xffb0fff0),
      onTertiary: Color(0xff000000),
      tertiaryContainer: Color(0xff7fd1c3),
      onTertiaryContainer: Color(0xff000e0b),
      error: Color(0xffffece9),
      onError: Color(0xff000000),
      errorContainer: Color(0xffffaea4),
      onErrorContainer: Color(0xff220001),
      surface: Color(0xff101417),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffffffff),
      outline: Color(0xffecf0f8),
      outlineVariant: Color(0xffbec3cb),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffdfe3e7),
      inversePrimary: Color(0xff084c73),
      primaryFixed: Color(0xffcce5ff),
      onPrimaryFixed: Color(0xff000000),
      primaryFixedDim: Color(0xff98ccf9),
      onPrimaryFixedVariant: Color(0xff001321),
      secondaryFixed: Color(0xffc7e7ff),
      onSecondaryFixed: Color(0xff000000),
      secondaryFixedDim: Color(0xff92cef6),
      onSecondaryFixedVariant: Color(0xff00131f),
      tertiaryFixed: Color(0xff9ef2e3),
      onTertiaryFixed: Color(0xff000000),
      tertiaryFixedDim: Color(0xff82d5c7),
      onTertiaryFixedVariant: Color(0xff001511),
      surfaceDim: Color(0xff101417),
      surfaceBright: Color(0xff4c5155),
      surfaceContainerLowest: Color(0xff000000),
      surfaceContainerLow: Color(0xff1c2024),
      surfaceContainer: Color(0xff2d3135),
      surfaceContainerHigh: Color(0xff383c40),
      surfaceContainerHighest: Color(0xff43474b),
    );
  }

  ThemeData darkHighContrast() {
    return theme(darkHighContrastScheme());
  }

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    splashFactory: InkSplash.splashFactory,
    colorScheme: colorScheme,
    fontFamily: "Cairo",
    textTheme: TextTheme().apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    scaffoldBackgroundColor: colorScheme.surface,
    canvasColor: colorScheme.surface,
  );

  List<ExtendedColor> get extendedColors => [];
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}
