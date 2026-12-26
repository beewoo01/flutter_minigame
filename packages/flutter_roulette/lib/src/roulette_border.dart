import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A ring drawn along the edge of the wheel.
///
/// Pass it as [RouletteWheel.border]. The ring is fixed; it does not rotate
/// with the wheel.
@immutable
class RouletteBorder {
  const RouletteBorder({
    this.width = 8,
    this.color = const Color(0xFF161616),
    this.dots,
  }) : assert(width >= 0);

  /// Thickness at the reference size (300). Scales with the wheel size.
  ///
  /// The ring is drawn over the outer edge of the wheel. A very thick ring
  /// covers the slot content (see `labelInset`, 11% of the size by default).
  final double width;

  final Color color;

  /// Dots on the ring. Null draws no dots.
  final RouletteBorderDots? dots;
}

/// Evenly spaced dots on a [RouletteBorder]. The first dot is at 12 o'clock.
@immutable
class RouletteBorderDots {
  const RouletteBorderDots({
    this.count = 12,
    this.radius = 2,
    this.color = const Color(0xFFFFFFFF),
  }) : assert(count > 0),
       assert(radius > 0);

  final int count;

  /// Dot radius at the reference size (300). It is limited to half of the
  /// border width so the dots stay on the ring.
  final double radius;

  final Color color;
}
