import 'package:flutter/material.dart';

class Breakpoints {
  Breakpoints._();
  static const double tablet = 600;
  static const double desktop = 1024;
}

enum DeviceType { mobile, tablet, desktop }

const double _designWidth = 402;

extension ResponsiveContext on BuildContext {
  Size get _screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => _screenSize.width;
  double get screenHeight => _screenSize.height;

  DeviceType get deviceType {
    if (screenWidth >= Breakpoints.desktop) return DeviceType.desktop;
    if (screenWidth >= Breakpoints.tablet) return DeviceType.tablet;
    return DeviceType.mobile;
  }

  bool get isMobile => deviceType == DeviceType.mobile;
  bool get isTablet => deviceType == DeviceType.tablet;
  bool get isDesktop => deviceType == DeviceType.desktop;

  T responsiveValue<T>({required T mobile, T? tablet, T? desktop}) {
    switch (deviceType) {
      case DeviceType.desktop:
        return desktop ?? tablet ?? mobile;
      case DeviceType.tablet:
        return tablet ?? mobile;
      case DeviceType.mobile:
        return mobile;
    }
  }

  double get pagePadding => responsiveValue(mobile: 20, tablet: 40, desktop: 96);

  int get gridColumns => responsiveValue(mobile: 1, tablet: 2, desktop: 3);

  double get clampedTextScale => MediaQuery.textScalerOf(this).scale(14) / 14;

  double get maxContentWidth =>
      responsiveValue(mobile: double.infinity, tablet: 720, desktop: 960);

  double get deviceScale => (screenWidth / _designWidth).clamp(0.82, 1.18);

  double scale(double designValue) => designValue * deviceScale;
}

class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.maxContentWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: context.pagePadding),
          child: child,
        ),
      ),
    );
  }
}
