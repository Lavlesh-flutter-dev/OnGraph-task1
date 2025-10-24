import 'package:flutter/material.dart';

class AppSize {
  static double height({
    required BuildContext context,
    required double frictionalHeight,
  }) {
    return MediaQuery.of(context).size.height * frictionalHeight;
  }

  static double width({
    required BuildContext context,
    required double frictionalWidth,
  }) {
    return MediaQuery.of(context).size.width * frictionalWidth;
  }

  static bool isTablet(BuildContext context) {
    return width(context: context, frictionalWidth: 1.0) >= 600;
  }

  static bool isMobile(BuildContext context) {
    return width(context: context, frictionalWidth: 1.0) < 600;
  }
}
