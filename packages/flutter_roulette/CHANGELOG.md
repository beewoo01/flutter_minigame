## 0.1.0

* Initial release.
* `RouletteWheel<T>`: keeps spinning while an async result loads, then decelerates onto it.
* `RouletteController` for spinning from outside the wheel.
* `RouletteOutcome` (`RouletteLanded`, `RouletteUnmatched`, `RouletteFailed`) and `UnmatchedResultPolicy`.
* Built-in `HeartPetalSlotPainter` and `SectorSlotPainter`, plus the `RouletteSlotPainter` extension point.
* `needlePosition` (`RouletteNeedlePosition.center` / `top`) to place the needle at the center or on the top edge.
* `border` (`RouletteBorder`, `RouletteBorderDots`) to draw a fixed ring, optionally with dots.
* `textStyle` on `DefaultCenterButton`, merged over the default style.