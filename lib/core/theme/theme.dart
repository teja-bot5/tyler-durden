import 'package:flutter/material.dart';

import 'inks.dart';
import 'space.dart';
import 'type.dart';

export 'inks.dart';
export 'space.dart';
export 'type.dart';

const _outline = BorderSide(color: Inks.ink, width: Brutal.border);
const _keyShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
  side: _outline,
);

/// The one theme: paper ground, ink outlines, flat blocks, hard shadows.
/// No gradients, no blur.
ThemeData buildTylerTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: Inks.ink,
    onPrimary: Inks.acid,
    secondary: Inks.acid,
    onSecondary: Inks.ink,
    tertiary: Inks.blue,
    onTertiary: Inks.ink,
    error: Inks.rec,
    onError: Inks.ink,
    surface: Inks.paper,
    onSurface: Inks.ink,
    surfaceContainerLowest: Inks.card,
    surfaceContainerLow: Inks.card,
    surfaceContainer: Inks.card,
    surfaceContainerHigh: Inks.card,
    surfaceContainerHighest: Inks.card,
    onSurfaceVariant: Inks.grey,
    outline: Inks.ink,
    outlineVariant: Inks.ink,
    shadow: Inks.ink,
    scrim: Inks.ink,
    inverseSurface: Inks.ink,
    onInverseSurface: Inks.paper,
    inversePrimary: Inks.acid,
    surfaceTint: Inks.paper,
  );

  final strong = TylerType.body.copyWith(fontWeight: FontWeight.w800);
  final textTheme = TextTheme(
    displayLarge: TylerType.shout,
    displayMedium: TylerType.displayLarge,
    displaySmall: TylerType.display,
    headlineLarge: TylerType.display,
    headlineMedium: TylerType.display,
    headlineSmall: TylerType.title,
    titleLarge: TylerType.title,
    titleMedium: TylerType.body,
    titleSmall: TylerType.body,
    bodyLarge: TylerType.body,
    bodyMedium: TylerType.body,
    bodySmall: TylerType.note,
    labelLarge: strong,
    labelMedium: TylerType.note,
    labelSmall: TylerType.label,
  );

  final minTarget = WidgetStateProperty.all(
    const Size(Sizes.target, Sizes.target + Space.s4),
  );
  final keyPadding = WidgetStateProperty.all(
    const EdgeInsets.symmetric(horizontal: Space.s24, vertical: Space.s12),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Inks.paper,
    canvasColor: Inks.paper,
    fontFamily: TylerType.yoursFamily,
    textTheme: textTheme,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Inks.acid,
    focusColor: Inks.acid,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Inks.paper,
      foregroundColor: Inks.ink,
      surfaceTintColor: Inks.paper,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: Space.margin,
      titleTextStyle: TylerType.display,
    ),
    iconTheme: const IconThemeData(color: Inks.ink),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.ink),
        overlayColor: WidgetStateProperty.all(Inks.acid),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(
          strong.copyWith(
            decoration: TextDecoration.underline,
            decorationThickness: 2,
          ),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: Space.s12),
        ),
        shape: WidgetStateProperty.all(const RoundedRectangleBorder()),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? Inks.paper : Inks.acid,
        ),
        foregroundColor: WidgetStateProperty.all(Inks.ink),
        overlayColor: WidgetStateProperty.all(Inks.card),
        minimumSize: minTarget,
        elevation: WidgetStateProperty.all(0),
        textStyle: WidgetStateProperty.all(strong),
        padding: keyPadding,
        shape: WidgetStateProperty.all(_keyShape),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(Inks.card),
        foregroundColor: WidgetStateProperty.all(Inks.ink),
        overlayColor: WidgetStateProperty.all(Inks.acid),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(strong),
        side: WidgetStateProperty.all(_outline),
        padding: keyPadding,
        shape: WidgetStateProperty.all(_keyShape),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.ink),
        minimumSize: minTarget,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Inks.acid : Inks.ink,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Inks.ink : Inks.card,
        ),
        side: WidgetStateProperty.all(_outline),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(TylerType.label),
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
          ),
        ),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: Inks.ink,
      inactiveTrackColor: Inks.card,
      thumbColor: Inks.ink,
      overlayColor: Inks.acid,
      activeTickMarkColor: Inks.acid,
      inactiveTickMarkColor: Inks.ink,
      valueIndicatorColor: Inks.ink,
      trackHeight: 6,
    ),
    menuTheme: const MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Inks.card),
        elevation: WidgetStatePropertyAll(0),
        shadowColor: WidgetStatePropertyAll(Inks.ink),
        surfaceTintColor: WidgetStatePropertyAll(Inks.card),
        side: WidgetStatePropertyAll(_outline),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Inks.card,
      surfaceTintColor: Inks.card,
      elevation: 0,
      shadowColor: Inks.ink,
      textStyle: strong,
      labelTextStyle: WidgetStateProperty.all(strong),
      shape: _keyShape,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Inks.ink,
      contentTextStyle: TylerType.body.copyWith(color: Inks.paper),
      actionTextColor: Inks.acid,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.all(Space.margin),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Inks.card,
      surfaceTintColor: Inks.card,
      elevation: 0,
      shadowColor: Inks.ink,
      titleTextStyle: TylerType.title,
      contentTextStyle: TylerType.body,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.dialogTop)),
        side: _outline,
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: Inks.paper,
      surfaceTintColor: Inks.paper,
      elevation: 0,
      shadowColor: Inks.ink,
      headerForegroundColor: Inks.ink,
      dividerColor: Inks.ink,
      todayBorder: _outline,
      dayStyle: TylerType.body,
      yearStyle: TylerType.body,
      weekdayStyle: TylerType.note,
      headerHeadlineStyle: TylerType.title,
      headerHelpStyle: TylerType.note,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: Inks.paper,
      elevation: 0,
      dialBackgroundColor: Inks.card,
      hourMinuteTextStyle: TylerType.displayLarge,
      helpTextStyle: TylerType.note,
      dayPeriodTextStyle: TylerType.body,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Inks.ink,
      selectionColor: Inks.acid,
      selectionHandleColor: Inks.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TylerType.note,
      hintStyle: TylerType.body.copyWith(color: Inks.grey),
      helperStyle: TylerType.note,
      counterStyle: TylerType.note,
      errorStyle: TylerType.note,
      border: InputBorder.none,
      focusedBorder: InputBorder.none,
      enabledBorder: InputBorder.none,
    ),
    dividerTheme: const DividerThemeData(
      color: Inks.ink,
      thickness: Brutal.border,
      space: Brutal.border,
    ),
    listTileTheme: ListTileThemeData(
      textColor: Inks.ink,
      iconColor: Inks.ink,
      titleTextStyle: strong,
      subtitleTextStyle: TylerType.note.copyWith(color: Inks.grey),
      minVerticalPadding: Space.s12,
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.margin),
    ),
  );
}
