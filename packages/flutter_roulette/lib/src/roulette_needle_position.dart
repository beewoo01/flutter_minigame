/// Where the needle is placed.
enum RouletteNeedlePosition {
  /// On the center button, pointing up (default).
  center,

  /// On the top rim, pointing down into the wheel. The back of the needle
  /// starts slightly outside the border, so the widget becomes taller than
  /// its `size` by that amount. Leave room for it in your layout.
  top,
}
