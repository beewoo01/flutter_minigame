/// Where the needle is placed.
enum RouletteNeedlePosition {
  /// On the center button, pointing up (default).
  center,

  /// On the top rim, pointing down into the wheel. The back of the needle
  /// starts slightly outside the border, so leave some margin above the wheel.
  top,
}

/// Where the needle is drawn.
enum RouletteNeedlePlacement {
  /// Next to the center button, pointing outward (default).
  hub,

  /// On the rim of the wheel, pointing inward. The back of the needle starts
  /// slightly outside the wheel's border, so leave some margin around the wheel.
  rim,
}
