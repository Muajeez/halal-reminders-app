/// Noor Design System spacing and corner radius tokens extracted from Figma.
library;

import 'package:flutter/widgets.dart';

/// Spacing scale constants (`space/4` through `space/24`).
abstract final class NoorSpacing {
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double minTouchTarget = 44.0;

  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: s20,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(s20);
  static const EdgeInsets controlPadding = EdgeInsets.symmetric(
    horizontal: s16,
    vertical: s12,
  );
}

/// Corner radius constants (`radius/0` through `radius/999`).
abstract final class NoorRadii {
  static const double r0 = 0.0;
  static const double r3 = 3.0;
  static const double r12 = 12.0;
  static const double r15 = 15.0;
  static const double r22 = 22.0;
  static const double r24 = 24.0;
  static const double r26 = 26.0;
  static const double r999 = 999.0;

  static const BorderRadius card = BorderRadius.all(Radius.circular(r22));
  static const BorderRadius cardLarge = BorderRadius.all(Radius.circular(r26));
  static const BorderRadius control = BorderRadius.all(Radius.circular(r15));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(r999));
}

/// Soft, restrained shadow tokens for light cards over `#F4F4F5`.
abstract final class NoorShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];
}
