import 'package:material_ui/material_ui.dart';

class AppStyles {
  // Brand / Accent Colors (iOS systemRed-inspired)
  static const Color primaryRed = Color(0xFFFF3B30);
  static const Color headerText = Colors.white;
  static const Color scaffoldBackground = Color(0xFF000000);
  static const Color listBackground = Colors.transparent;

  // Navigation Bar Colors
  static const Color bottomNavBg = Colors.transparent;
  static const Color bottomNavSelected = Color(0xFFFF3B30);
  static const Color bottomNavUnselected = Color(0xFF8E8E93);

  // Text Colors
  static const Color textDark = Colors.white;
  static const Color textGray = Color(0xFF8E8E93);
  static const Color textBlack = Color(0xFF1C1C1E);

  // Border Colors
  static const Color dividerColor = Color(0xFF38383A);

  static bool isIOS(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.iOS;
  }

  static Color getScaffoldBackground(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    if (isIOS(context)) {
      return isLight ? const Color(0xFFF2F2F7) : const Color(0xFF000000);
    }
    return isLight ? const Color(0xFFF8F9FA) : const Color(0xFF121212);
  }

  static Color getCardColor(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    if (isIOS(context)) {
      return isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1C1C1E);
    }
    return isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1E1E1E);
  }

  static Color getSecondaryFillColor(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    if (isIOS(context)) {
      return isLight ? const Color(0xFFE5E5EA) : const Color(0xFF2C2C2E);
    }
    return isLight ? const Color(0xFFE9ECEF) : const Color(0xFF2C2C2C);
  }

  static Color getNavBarColor(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    if (isIOS(context)) {
      return isLight
          ? const Color(0xFFF9F9F9).withValues(alpha: 0.94)
          : const Color(0xFF1C1C1E).withValues(alpha: 0.94);
    }
    return isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1B1B1B);
  }

  static Color getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }

  static Color getSubtextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF6C6C70)
        : const Color(0xFF8E8E93);
  }

  static Color getIconColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF3C3C43)
        : const Color(0xFFEBEBF5);
  }

  static Color getDividerColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFC6C6C8)
        : const Color(0xFF38383A);
  }

  static Color getChevronColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFC7C7CC)
        : const Color(0xFF48484A);
  }

  // Text Styles
  static const TextStyle headerTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: headerText,
  );

  static const TextStyle headerActionStyle = TextStyle(
    fontSize: 16,
    color: headerText,
  );

  static const TextStyle mediaTitleStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: textDark,
  );

  static const TextStyle mediaDurationStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: textDark,
  );

  static const TextStyle importOptionStyle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: textDark,
  );
}

