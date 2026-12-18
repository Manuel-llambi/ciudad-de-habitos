import 'dart:ui';

/// Shape helpers shared by every building stage painter.

/// A fill paint of [color]. Scene elements are fill only.
Paint fill(Color color) => Paint()..color = color;

/// Path through [points], closed.
Path polygon(List<Offset> points) => Path()..addPolygon(points, true);

/// Plot-local tile coordinates (u, v in 0..2) to pixels, origin at the
/// diamond center.
Offset tile(double u, double v) => Offset((u - v) * 32, (u + v - 2) * 16);
