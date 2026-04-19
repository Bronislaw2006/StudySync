import 'package:flutter/material.dart';

class Responsive {
  // Breakpoints
  static const double mobileMax = 600;
  static const double tabletMax = 1200;
  static const double desktopMin = 1200;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileMax;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width < tabletMax &&
      MediaQuery.of(context).size.width >= mobileMax;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopMin;

  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static bool isCompactWidth(BuildContext context) =>
      screenWidth(context) < 420;

  // Responsive padding
  static double padding(
    BuildContext context, {
    double mobile = 12,
    double tablet = 20,
    double desktop = 32,
  }) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }

  static EdgeInsets paddingAll(
    BuildContext context, {
    double? mobile,
    double? tablet,
    double? desktop,
  }) {
    final p = padding(
      context,
      mobile: mobile ?? 12,
      tablet: tablet ?? 20,
      desktop: desktop ?? 32,
    );
    return EdgeInsets.all(p);
  }

  static EdgeInsets horizontal(
    BuildContext context, {
    double? mobile,
    double? tablet,
    double? desktop,
  }) {
    final p = padding(
      context,
      mobile: mobile ?? 12,
      tablet: tablet ?? 20,
      desktop: desktop ?? 32,
    );
    return EdgeInsets.symmetric(horizontal: p);
  }

  // Responsive font sizes
  static double h1(BuildContext context) => (isMobile(context)
      ? 24.0
      : isTablet(context)
      ? 28.0
      : 32.0);

  static double h2(BuildContext context) => (isMobile(context)
      ? 18.0
      : isTablet(context)
      ? 22.0
      : 26.0);

  static double h3(BuildContext context) => (isMobile(context)
      ? 16.0
      : isTablet(context)
      ? 18.0
      : 20.0);

  static double bodyLarge(BuildContext context) =>
      (isMobile(context) ? 14.0 : 16.0);

  static double body(BuildContext context) => (isMobile(context) ? 13.0 : 14.0);

  // Sidebar width
  static double getSidebarWidth(BuildContext context) =>
      isMobile(context) ? 60 : 260;

  static bool showIconOnlyNavigation(BuildContext context) => isMobile(context);

  static double getIconSize(BuildContext context, {double base = 24}) {
    final factor = isMobile(context)
        ? 0.8
        : isTablet(context)
        ? 0.9
        : 1.0;
    return base * factor;
  }

  // Card max width
  static double cardMaxWidth(BuildContext context) => isMobile(context)
      ? screenWidth(context) * 0.95
      : isTablet(context)
      ? 420
      : 500;

  // Grid columns
  static int gridColumns(BuildContext context) => isMobile(context)
      ? 2
      : isTablet(context)
      ? 3
      : 4;

  static int adaptiveColumns(
    BuildContext context, {
    double minTileWidth = 220,
    int minColumns = 1,
    int? maxColumns,
  }) {
    final width = screenWidth(context);
    final horizontalPadding = padding(context) * 2;
    final usableWidth = (width - horizontalPadding).clamp(
      minTileWidth,
      double.infinity,
    );
    final calculated = (usableWidth / minTileWidth).floor();
    final bounded = calculated < minColumns ? minColumns : calculated;
    if (maxColumns == null) {
      return bounded;
    }
    return bounded > maxColumns ? maxColumns : bounded;
  }
}
