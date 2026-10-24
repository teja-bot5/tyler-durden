import 'package:flutter/material.dart';

import 'inks.dart';
import 'space.dart';
import 'type.dart';

export 'inks.dart';
export 'space.dart';
export 'type.dart';

/// The one theme. Dark toner ground, stock text, no shadows, no gradients.
ThemeData buildTylerTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Inks.stock,
    onPrimary: Inks.toner,
    secondary: Inks.soap,
    onSecondary: Inks.toner,
    tertiary: Inks.tube,
    onTertiary: Inks.toner,
    error: Inks.blood,
    onError: Inks.stock,
    surface: Inks.toner,
    onSurface: Inks.stock,
    surfaceContainerLowest: Inks.toner,
    surfaceContainerLow: Inks.smudge,
    surfaceContainer: Inks.smudge,
    surfaceContainerHigh: Inks.smudge,
    surfaceContainerHighest: Inks.smudge,
    onSurfaceVariant: Inks.stock,
    outline: Inks.stock,
    outlineVariant: Inks.smudge,
    shadow: Inks.toner,
    scrim: Inks.toner,
    inverseSurface: Inks.stock,
    onInverseSurface: Inks.toner,
    inversePrimary: Inks.toner,
    surfaceTint: Inks.toner,
  );

  final onDark = TylerType.body.copyWith(color: Inks.stock);
  final noteOnDark = TylerType.note.copyWith(color: Inks.stock);
  final textTheme = TextTheme(
    displayLarge: TylerType.shout,
    displayMedium: TylerType.displayLarge.copyWith(color: Inks.stock),
    displaySmall: TylerType.display.copyWith(color: Inks.stock),
    headlineLarge: TylerType.display.copyWith(color: Inks.stock),
    headlineMedium: TylerType.display.copyWith(color: Inks.stock),
    headlineSmall: TylerType.title.copyWith(color: Inks.stock),
    titleLarge: TylerType.title.copyWith(color: Inks.stock),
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
    scaffoldBackgroundColor: Inks.toner,
    canvasColor: Inks.toner,
    fontFamily: TylerType.courierFamily,
    textTheme: textTheme,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Inks.smudge,
    focusColor: Inks.tube,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Inks.toner,
      foregroundColor: Inks.stock,
      surfaceTintColor: Inks.toner,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: Space.margin,
      titleTextStyle: TylerType.display.copyWith(color: Inks.stock),
    ),
    iconTheme: const IconThemeData(color: Inks.stock),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.stock),
        overlayColor: WidgetStateProperty.all(Inks.smudge),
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
        backgroundColor: WidgetStateProperty.all(Inks.stock),
        foregroundColor: WidgetStateProperty.all(Inks.toner),
        overlayColor: WidgetStateProperty.all(Inks.aged1),
        minimumSize: minTarget,
        elevation: WidgetStateProperty.all(0),
        textStyle: WidgetStateProperty.all(TylerType.body),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: Space.s24),
        ),
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(Radii.slip)),
          ),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.stock),
        overlayColor: WidgetStateProperty.all(Inks.smudge),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(onDark),
        side: WidgetStateProperty.all(const BorderSide(color: Inks.stock)),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: Space.s24),
        ),
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(Radii.slip)),
          ),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Inks.stock),
        minimumSize: minTarget,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Inks.toner : Inks.stock,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Inks.stock : Inks.toner,
        ),
        side: WidgetStateProperty.all(const BorderSide(color: Inks.stock)),
        minimumSize: minTarget,
        textStyle: WidgetStateProperty.all(TylerType.body),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: Inks.stock,
      inactiveTrackColor: Inks.smudge,
      thumbColor: Inks.stock,
      overlayColor: Inks.smudge,
      activeTickMarkColor: Inks.toner,
      inactiveTickMarkColor: Inks.stock,
      valueIndicatorColor: Inks.stock,
    ),
    menuTheme: const MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Inks.smudge),
        elevation: WidgetStatePropertyAll(0),
        shadowColor: WidgetStatePropertyAll(Inks.toner),
        surfaceTintColor: WidgetStatePropertyAll(Inks.smudge),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Inks.smudge,
      surfaceTintColor: Inks.smudge,
      elevation: 0,
      shadowColor: Inks.toner,
      textStyle: onDark,
      labelTextStyle: WidgetStateProperty.all(onDark),
      shape: const RoundedRectangleBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Inks.stock,
      contentTextStyle: TylerType.body,
      actionTextColor: Inks.toner,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.all(Space.margin),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.slip)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Inks.stock,
      surfaceTintColor: Inks.stock,
      elevation: 0,
      shadowColor: Inks.toner,
      titleTextStyle: TylerType.title,
      contentTextStyle: TylerType.body,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Radii.dialogTop),
        ),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: Inks.smudge,
      surfaceTintColor: Inks.smudge,
      elevation: 0,
      shadowColor: Inks.toner,
      headerForegroundColor: Inks.stock,
      dividerColor: Inks.stock,
      todayBorder: const BorderSide(color: Inks.stock),
      dayStyle: TylerType.body,
      yearStyle: TylerType.body,
      weekdayStyle: TylerType.note,
      headerHeadlineStyle: TylerType.title,
      headerHelpStyle: TylerType.note,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: Inks.smudge,
      elevation: 0,
      dialBackgroundColor: Inks.toner,
      hourMinuteTextStyle: TylerType.display.copyWith(fontSize: 48),
      helpTextStyle: TylerType.note,
      dayPeriodTextStyle: TylerType.body,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Inks.toner,
      selectionColor: Inks.aged2,
      selectionHandleColor: Inks.blood,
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
      color: Inks.smudge,
      thickness: Sizes.hairline,
      space: Sizes.hairline,
    ),
    listTileTheme: ListTileThemeData(
      textColor: Inks.stock,
      iconColor: Inks.stock,
      titleTextStyle: onDark,
      subtitleTextStyle: noteOnDark,
      minVerticalPadding: Space.s12,
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.margin),
    ),
  );
}
