import 'package:flutter/widgets.dart';

import '../constants/app_sizes.dart';

/// Below this width the app uses the phone layout: bottom tabs,
/// a floating + button and full-screen forms.
const double kWideBreakpoint = AppSizes.kWideBreakpoint;

bool isWide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;
