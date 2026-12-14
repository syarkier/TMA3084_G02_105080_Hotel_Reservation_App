import 'dart:math';

import 'package:flutter/widgets.dart';

/// Forms are easier to read when they are not wider than this.
const maxFormWidth = 600.0;

/// Padding for a scrolling form. On a phone it is [base] on every side.
/// On a wide screen (a tablet) the side padding grows so the form stays
/// [maxFormWidth] wide and sits in the middle.
EdgeInsets formPadding(BuildContext context, double base) {
  final width = MediaQuery.sizeOf(context).width;
  final side = max(base, (width - maxFormWidth) / 2);
  return EdgeInsets.symmetric(horizontal: side, vertical: base);
}
