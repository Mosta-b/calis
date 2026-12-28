import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color bg = Color(0xFF0B0D11);
  static const Color surface = Color(0xFF151920);
  static const Color surfaceHigh = Color(0xFF1E242E);
  static const Color surfaceHigher = Color(0xFF28303C);
  static const Color stroke = Color(0xFF2B3340);
  static const Color text = Color(0xFFF5F2EB);
  static const Color muted = Color(0xFF98A2B1);
  static const Color orange = Color(0xFFFF6A2B);
  static const Color orangeDeep = Color(0xFFD84A12);
  static const Color lime = Color(0xFFC7F03A);
  static const Color red = Color(0xFFFF4D6D);
  static const Color blue = Color(0xFF5BC8FF);
  static const Color ink = Color(0xFF170A03);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Barlow',
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.orange,
      onPrimary: AppColors.ink,
      secondary: AppColors.lime,
      onSecondary: Color(0xFF101503),
      surface: AppColors.bg,
      onSurface: AppColors.text,
      error: AppColors.red,
      onError: Colors.white,
      outline: AppColors.stroke,
    ),
  );

  final text = base.textTheme.apply(
    bodyColor: AppColors.text,
    displayColor: AppColors.text,
  );

  TextStyle display(double size, {double height = 0.95}) => TextStyle(
    fontFamily: 'BarlowCondensed',
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: height,
    letterSpacing: 0.2,
    color: AppColors.text,
  );

  final textTheme = text.copyWith(
    displayLarge: display(54),
    displayMedium: display(44, height: 0.98),
    displaySmall: display(36, height: 1.0),
    headlineLarge: display(31, height: 1.03),
    headlineMedium: display(27, height: 1.05),
    headlineSmall: display(23, height: 1.08),
    titleLarge: text.titleLarge?.copyWith(
      fontFamily: 'BarlowCondensed',
      fontWeight: FontWeight.w700,
      fontSize: 21,
      letterSpacing: 0.4,
      height: 1.1,
    ),
    titleMedium: text.titleMedium?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.25,
    ),
    titleSmall: text.titleSmall?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ),
    bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
    bodyMedium: text.bodyMedium?.copyWith(fontSize: 14, height: 1.42),
    bodySmall: text.bodySmall?.copyWith(
      fontSize: 12.5,
      height: 1.38,
      color: AppColors.muted,
    ),
    labelLarge: text.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelMedium: text.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
    ),
    labelSmall: text.labelSmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.0,
    ),
  );

  final buttonText = const TextStyle(
    fontFamily: 'Barlow',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: const IconThemeData(color: AppColors.text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.surfaceHigher,
        disabledForegroundColor: AppColors.muted,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        textStyle: buttonText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        disabledForegroundColor: AppColors.muted,
        side: const BorderSide(color: AppColors.stroke, width: 1.2),
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        textStyle: buttonText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.orange,
        textStyle: buttonText.copyWith(fontSize: 15),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.text,
        highlightColor: AppColors.orange.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      hintStyle: const TextStyle(color: AppColors.muted),
      labelStyle: const TextStyle(color: AppColors.muted),
      floatingLabelStyle: const TextStyle(color: AppColors.orange),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder(AppColors.stroke),
      enabledBorder: inputBorder(AppColors.stroke),
      focusedBorder: inputBorder(AppColors.orange, 1.6),
      errorBorder: inputBorder(AppColors.red, 1.4),
      focusedErrorBorder: inputBorder(AppColors.red, 1.6),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.text,
      contentTextStyle: const TextStyle(
        color: AppColors.ink,
        fontFamily: 'Barlow',
        fontSize: 14.5,
        fontWeight: FontWeight.w500,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actionTextColor: AppColors.orangeDeep,
      elevation: 4,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: AppColors.stroke,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.orange,
      inactiveTrackColor: AppColors.stroke,
      thumbColor: AppColors.text,
      overlayColor: AppColors.orange.withValues(alpha: 0.16),
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.orange,
      linearTrackColor: AppColors.stroke,
      circularTrackColor: AppColors.stroke,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.stroke,
      thickness: 1,
      space: 1,
    ),
  );
}
