import 'package:flutter/material.dart';

import 'inks.dart';
import 'space.dart';
import 'type.dart';

export 'inks.dart';
export 'space.dart';
export 'type.dart';

/// The one theme. Graphite ground, bone text, his red. No shadows, no
/// gradients.
ThemeData buildTylerTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Inks.bone,
    onPrimary: Inks.ink,
    secondary: Inks.signal,
    onSecondary: Inks.ink,
    tertiary: Inks.held,
    onTertiary: Inks.ink,
    error: Inks.signal,
    onError: Inks.bone,
    surface: Inks.ink,
    onSurface: Inks.bone,
    surfaceContainerLowest: Inks.ink,
    surfaceContainerLow: Inks.panel,
    surfaceContainer: Inks.panel,
    surfaceContainerHigh: Inks.panel,
    surfaceContainerHighest: Inks.panel,
    onSurfaceVariant: Inks.dim,
    outline: Inks.bone,
    outlineVariant: Inks.line,
    shadow: Inks.ink,
    scrim: Inks.ink,
    inverseSurface: Inks.bone,
    onInverseSurface: Inks.ink,
    inversePrimary: Inks.ink,
    surfaceTint: Inks.ink,
  );

  final onDark = TylerType.body.copyWith(color: Inks.bone);
  final noteOnDark = TylerType.note.copyWith(color: Inks.bone);
  final textTheme = TextTheme(
    displayLarge: TylerType.shout,
    displayMedium: TylerType.displayLarge.copyWith(color: Inks.bone),
    displaySmall: TylerType.display.copyWith(color: Inks.bone),
    headlineLarge: TylerType.display.copyWith(color: Inks.bone),
    headlineMedium: TylerType.display.copyWith(color: Inks.bone),
    headlineSmall: TylerType.title.copyWith(color: Inks.bone),
    titleLarge: TylerType.title.copyWith(color: Inks.bone),
    titleMedium: onDark,
    titleSmall: onDark,
    bodyLarge: onDark,
    bodyMedium: onDark,
    bodySmall: noteOnDark,
    labelLarge: onDark,
    labelMedium: noteOnDark,
    labelSmall: noteOnDark,
  );

  final minTarget = WidgetStateProperty.all(
    const Size(Sizes.target, Sizes.target),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Inks.ink,
    canvasColor: Inks.ink,
    fontFamily: TylerType.yoursFamily,
    textTheme: textTheme,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Inks.panel,
    focusColor: Inks.held,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Inks.ink,
      foregroundColor: Inks.bone,
      surfaceTintColor: Inks.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: Space.margin,
      titleTextStyle: TylerType.display.copyWith(color: Inks.bone),
    ),
    iconTheme: const IconThemeData(color: Inks.bone),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.bone),
        overlayColor: WidgetStateProperty.all(Inks.panel),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(
          onDark.copyWith(decoration: TextDecoration.underline),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: Space.s12),
        ),
        shape: WidgetStateProperty.all(const RoundedRectangleBorder()),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(Inks.bone),
        foregroundColor: WidgetStateProperty.all(Inks.ink),
        overlayColor: WidgetStateProperty.all(Inks.pressed),
        minimumSize: minTarget,
        elevation: WidgetStateProperty.all(0),
        textStyle: WidgetStateProperty.all(TylerType.body),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: Space.s24),
        ),
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
          ),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.bone),
        overlayColor: WidgetStateProperty.all(Inks.panel),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(onDark),
        side: WidgetStateProperty.all(const BorderSide(color: Inks.bone)),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: Space.s24),
        ),
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
          ),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.bone),
        minimumSize: minTarget,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Inks.ink : Inks.bone,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Inks.bone : Inks.ink,
        ),
        side: WidgetStateProperty.all(const BorderSide(color: Inks.bone)),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(TylerType.body),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: Inks.bone,
      inactiveTrackColor: Inks.panel,
      thumbColor: Inks.bone,
      overlayColor: Inks.panel,
      activeTickMarkColor: Inks.ink,
      inactiveTickMarkColor: Inks.bone,
      valueIndicatorColor: Inks.bone,
    ),
    menuTheme: const MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Inks.panel),
        elevation: WidgetStatePropertyAll(0),
        shadowColor: WidgetStatePropertyAll(Inks.ink),
        surfaceTintColor: WidgetStatePropertyAll(Inks.panel),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Inks.panel,
      surfaceTintColor: Inks.panel,
      elevation: 0,
      shadowColor: Inks.ink,
      textStyle: onDark,
      labelTextStyle: WidgetStateProperty.all(onDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.display)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Inks.bone,
      contentTextStyle: TylerType.body,
      actionTextColor: Inks.ink,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.all(Space.margin),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Inks.bone,
      surfaceTintColor: Inks.bone,
      elevation: 0,
      shadowColor: Inks.ink,
      titleTextStyle: TylerType.title,
      contentTextStyle: TylerType.body,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Radii.dialogTop),
        ),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: Inks.panel,
      surfaceTintColor: Inks.panel,
      elevation: 0,
      shadowColor: Inks.ink,
      headerForegroundColor: Inks.bone,
      dividerColor: Inks.bone,
      todayBorder: const BorderSide(color: Inks.bone),
      dayStyle: TylerType.body,
      yearStyle: TylerType.body,
      weekdayStyle: TylerType.note,
      headerHeadlineStyle: TylerType.title,
      headerHelpStyle: TylerType.note,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: Inks.panel,
      elevation: 0,
      dialBackgroundColor: Inks.ink,
      hourMinuteTextStyle: TylerType.display.copyWith(fontSize: 48),
      helpTextStyle: TylerType.note,
      dayPeriodTextStyle: TylerType.body,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Inks.ink,
      selectionColor: Inks.held,
      selectionHandleColor: Inks.signal,
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TylerType.note,
      hintStyle: TylerType.body,
      helperStyle: TylerType.note,
      counterStyle: TylerType.note,
      errorStyle: TylerType.note,
      border: InputBorder.none,
      focusedBorder: InputBorder.none,
      enabledBorder: InputBorder.none,
    ),
    dividerTheme: const DividerThemeData(
      color: Inks.panel,
      thickness: Sizes.hairline,
      space: Sizes.hairline,
    ),
    listTileTheme: ListTileThemeData(
      textColor: Inks.bone,
      iconColor: Inks.bone,
      titleTextStyle: onDark,
      subtitleTextStyle: noteOnDark,
      minVerticalPadding: Space.s12,
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.margin),
    ),
  );
}
