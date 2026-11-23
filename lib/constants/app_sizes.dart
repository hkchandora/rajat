import 'package:flutter/widgets.dart';

/// Centralized size, padding, radius, and dimension constants for Hotel Rajat app.
abstract class AppSizes {
  // Padding & Spacing Values
  static const double p2 = 2.0;
  static const double p4 = 4.0;
  static const double p8 = 8.0;
  static const double p10 = 10.0;
  static const double p12 = 12.0;
  static const double p14 = 14.0;
  static const double p16 = 16.0;
  static const double p18 = 18.0;
  static const double p20 = 20.0;
  static const double p22 = 22.0;
  static const double p24 = 24.0;
  static const double p28 = 28.0;
  static const double p32 = 32.0;
  static const double p36 = 36.0;
  static const double p40 = 40.0;
  static const double p48 = 48.0;

  // Corner Radii
  static const double r4 = 4.0;
  static const double r10 = 10.0;
  static const double r12 = 12.0;
  static const double r14 = 14.0;
  static const double r20 = 20.0;

  // Layout Breakpoints & Constraints
  static const double kWideBreakpoint = 760.0;
  static const double maxFormWidth = 400.0;
  static const double maxKeyCardsWidth = 260.0;
  static const double maxKeyCardsHeight = 120.0;
  static const double maxPageWidth = 1180.0;
  static const double maxSettingsWidth = 680.0;

  // Component Dimensions
  static const double buttonHeight = 50.0;
  static const double inputContentPaddingV = 14.0;
  static const double inputContentPaddingH = 16.0;
  static const double iconSize = 20.0;
  static const double logoSizeDesktop = 38.0;
  static const double logoSizeMobile = 72.0;
}

// Reusable Vertical Spacing Widgets (SizedBox)
const SizedBox gapH4 = SizedBox(height: AppSizes.p4);
const SizedBox gapH8 = SizedBox(height: AppSizes.p8);
const SizedBox gapH12 = SizedBox(height: AppSizes.p12);
const SizedBox gapH14 = SizedBox(height: AppSizes.p14);
const SizedBox gapH16 = SizedBox(height: AppSizes.p16);
const SizedBox gapH18 = SizedBox(height: AppSizes.p18);
const SizedBox gapH20 = SizedBox(height: AppSizes.p20);
const SizedBox gapH24 = SizedBox(height: AppSizes.p24);
const SizedBox gapH28 = SizedBox(height: AppSizes.p28);
const SizedBox gapH32 = SizedBox(height: AppSizes.p32);
const SizedBox gapH36 = SizedBox(height: AppSizes.p36);
const SizedBox gapH40 = SizedBox(height: AppSizes.p40);
const SizedBox gapH48 = SizedBox(height: AppSizes.p48);

// Reusable Horizontal Spacing Widgets (SizedBox)
const SizedBox gapW4 = SizedBox(width: AppSizes.p4);
const SizedBox gapW8 = SizedBox(width: AppSizes.p8);
const SizedBox gapW10 = SizedBox(width: AppSizes.p10);
const SizedBox gapW12 = SizedBox(width: AppSizes.p12);
const SizedBox gapW16 = SizedBox(width: AppSizes.p16);
const SizedBox gapW20 = SizedBox(width: AppSizes.p20);
const SizedBox gapW24 = SizedBox(width: AppSizes.p24);
