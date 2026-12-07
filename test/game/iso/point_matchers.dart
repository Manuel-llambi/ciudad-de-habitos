import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Matches a [Point<double>] within [tolerance] on each axis.
Matcher isPointCloseTo(double x, double y, [double tolerance = 1e-9]) =>
    isA<Point<double>>()
        .having((p) => p.x, 'x', closeTo(x, tolerance))
        .having((p) => p.y, 'y', closeTo(y, tolerance));
