# flutter_roulette

<p align="center">
  <img src="https://raw.githubusercontent.com/beewoo01/flutter_minigame/main/packages/flutter_roulette/doc/demo.gif" width="270" alt="flutter_roulette demo">
</p>

A customizable roulette (spin wheel / fortune wheel / prize wheel) widget for Flutter that **keeps spinning while your async result loads, then eases smoothly onto it**.

Most spin-wheel packages decide the result first and animate to it. This one is built for the opposite flow: the result usually comes from a server, so the wheel starts spinning immediately, waits for your future, and decelerates onto the winning slot with no visible jump when the result arrives.

## Features

- Spins right away and keeps going until your async result arrives (with a minimum spin time so fast responses don't look abrupt).
- Smooth hand-off from constant-speed spin to deceleration, with no speed jump.
- Generic over any item type: `RouletteWheel<T>`.
- Safe failure handling: if the request returns `null`, throws, or times out, the wheel stops on a slot boundary so no slot looks like a winner.
- Two built-in slot shapes (heart petals, plain sectors), plus a `RouletteSlotPainter` you can implement for your own shape.
- Custom slot content, center button, and needle via builders.
- Spin from a button on the wheel or from outside with `RouletteController`.
- Pure Flutter `widgets` / `painting` layer, no third-party dependencies, no assets.
- Needle at the center or on the top edge, plus an optional border ring with dots.

## Getting started

```yaml
dependencies:
  flutter_roulette: ^0.1.0
```

```dart
import 'package:flutter_roulette/flutter_roulette.dart';
```

## Usage

```
RouletteWheel<String>(
  items: const ['Coffee', 'Cake', 'Coupon', 'Try again'],
  itemBuilder: (context, item, slot) => Text(
    item,
    style: TextStyle(
      fontSize: 14 * slot.scale,
      fontWeight: FontWeight.bold,
      color: const Color(0xFF7A1F45),
    ),
  ),
  // Called when the user taps the center button. Return the winning item.
  onSpinRequested: () => myApi.draw(),
  onCompleted: (outcome) {
    switch (outcome) {
      case RouletteLanded(:final result, :final index):
        print('Won "$result" on slot #$index');
      case RouletteUnmatched(:final result):
        print('Server returned "$result", which is not on the wheel');
      case RouletteFailed(:final error):
        print('Request failed: $error');
    }
  },
)
```

Slot `0` starts under the needle, and slots continue clockwise.

### How a spin works

1. The user taps the center button (or you call `controller.spin()`). The wheel starts turning at constant speed immediately.
2. `onSpinRequested` is called. The wheel waits for both your result and `RouletteSpinConfig.minSpinDuration`.
3. The wheel decelerates from its current position onto the result slot, then calls `onCompleted`.

### Handling the outcome

`onCompleted` receives a sealed `RouletteOutcome<T>`:

| Outcome | Meaning |
| --- | --- |
| `RouletteLanded(result, index)` | Stopped on the slot matching the result. |
| `RouletteUnmatched(result, landedIndex)` | A result came back but it isn't in `items`. `landedIndex` is the slot it stopped on, or `null` if it stopped on a boundary (see `UnmatchedResultPolicy`). |
| `RouletteFailed(error)` | The result was `null`, or the request threw or timed out. The wheel stops on a slot boundary. |

If the same value appears in more than one slot, the wheel stops on one of them at random. Results are matched with `==` by default. Pass `itemEquals` to compare differently.

### Spin from outside

```dart
final controller = RouletteController<String>();

RouletteWheel<String>(controller: controller, /* ... */);

ListenableBuilder(
  listenable: controller,
  builder: (context, _) => FilledButton(
    onPressed: controller.isSpinning ? null : () => controller.spin(),
    child: const Text('Spin'),
  ),
);

// Don't forget: controller.dispose();
```

`controller.spin()` completes with the final `RouletteOutcome`, or `null` if the wheel is disabled, loading, already spinning, not attached, or removed from the tree mid-spin. One controller can drive one wheel.

### Disabled and loading states

```dart
RouletteWheel<String>(
  enabled: canSpin,                 // false: tapping the button does not spin
  onTapDisabled: () => showHint(),  // called when tapped while disabled
  isLoading: itemsLoading,          // true: draws placeholder slots, hides content
  placeholderSlotCount: 6,
  /* ... */
)
```

### Configuring the spin

```dart
RouletteWheel<String>(
  spinConfig: const RouletteSpinConfig(
    turnDuration: Duration(milliseconds: 600),
    minSpinDuration: Duration(milliseconds: 1500),
    minExtraTurns: 1.5,
    requestTimeout: Duration(seconds: 5),
    unmatchedPolicy: UnmatchedResultPolicy.boundary,
  ),
  /* ... */
)
```

| Option | Default | Description |
| --- | --- | --- |
| `turnDuration` | 600 ms | Time for one full turn while waiting for the result. |
| `minSpinDuration` | 1500 ms | Minimum spin time even if the result arrives sooner. |
| `minExtraTurns` | 1.5 | Minimum extra turns while decelerating. |
| `landingJitter` | 0.3 | Random offset from the slot center, as a fraction of slot width (must be below 0.5). |
| `decelerationCurve` | `EaseOutCurve()` | Deceleration curve. `EaseOutCurve(power: 3)` is easeOutCubic; use 4 or 5 for a longer glide. |
| `requestTimeout` | none | If set, a slower request is treated as failed. |
| `unmatchedPolicy` | `randomSlot` | Where to stop when the result is not in `items`: a random slot, or a slot boundary. |

### Slot shapes

```dart
RouletteWheel<String>(
  slotPainter: const SectorSlotPainter(
    colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
  ),
  /* ... */
)
```

Built in: `HeartPetalSlotPainter` (default) and `SectorSlotPainter`.

For your own shape, extend `RouletteSlotPainter`. When `paintSlot` is called, the canvas origin is the wheel center and the slot is rotated to point up.

```dart
class DiamondSlotPainter extends RouletteSlotPainter {
  const DiamondSlotPainter();

  @override
  void paintSlot(Canvas canvas, RouletteSlotGeometry slot) {
    final half = slot.sweepAngle / 2;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(-slot.radius * math.sin(half), -slot.radius * math.cos(half))
      ..lineTo(slot.radius * math.sin(half), -slot.radius * math.cos(half))
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = slot.index.isEven ? const Color(0xFFFFB300) : const Color(0xFFFFE082),
    );
  }

  @override
  bool shouldRepaint(DiamondSlotPainter oldPainter) => false;
}
```

(`import 'dart:math' as math;`) Optional hooks: `paintBackground` and `paintOverlay` (dividers, rims).

### Custom center button and needle

```dart
RouletteWheel<String>(
  centerBuilder: (context, details) => Container(
    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF161616)),
    alignment: Alignment.center,
    child: Text(details.isSpinning ? '...' : 'GO'),
  ),
  needleBuilder: (context, size) => MyNeedle(size: size),
  /* ... */
)
```

`RouletteCenterDetails` provides `diameter`, `scale`, `enabled`, `isSpinning`, and `isLoading`. Tap handling stays in `RouletteWheel`, so builders only draw. Defaults are `DefaultCenterButton` and `DefaultNeedle`.

### Needle position

```dart
RouletteWheel<String>(
  needlePosition: RouletteNeedlePosition.top,
  /* ... */
)
```

`RouletteNeedlePosition.center` (default) puts the needle at the center of the wheel. `top` moves it to the top edge, pointing at the wheel, with its back sticking out slightly above the rim. With `top` the widget becomes taller than `size` by that overhang, so account for it in your layout. A custom `needleBuilder` should draw a needle pointing up; the wheel rotates it for `top`.

### Border

```dart
RouletteWheel<String>(
  border: const RouletteBorder(
    width: 8,
    color: Color(0xFF161616),
    dots: RouletteBorderDots(count: 12, radius: 2, color: Color(0xFFFFFFFF)),
  ),
  /* ... */
)
```

A fixed ring drawn over the edge of the wheel; it does not rotate. `border: null` (default) draws nothing, and `dots: null` draws a ring without dots. `width` and `radius` are given at the reference size (300) and scale with `size`. A very thick ring covers slot content, so raise `labelInset` if needed.

### Fonts

Slot text is built by your `itemBuilder`, so you control the font there:

```dart
itemBuilder: (context, item, slot) => Text(
  item,
  style: TextStyle(fontFamily: 'Pretendard', fontSize: 14 * slot.scale),
),
```

The only text the package draws itself is the label of the default center button. Pass a `textStyle` to change it; it is merged over the default (white, bold, `14 * scale`):

```dart
centerBuilder: (context, details) => DefaultCenterButton(
  details: details,
  label: 'GO',
  textStyle: const TextStyle(fontFamily: 'Pretendard'),
),
```

### Sizing

`size` sets the wheel's width and height (default 300). `slot.scale` and `details.scale` equal `size / 300`; use them to scale text and borders with the wheel. Fine-tune with `labelInset` (distance from the rim to slot content) and `centerDiameterFactor`.

## Example

A full demo with a fake server (random delay, occasional failure, and an item not on the wheel), controller spinning, and toggles for the enabled, loading, shape, needle position and border options is in [`example/`](example).

## Contributing

Issues and pull requests are welcome at [github.com/beewoo01/flutter_minigame](https://github.com/beewoo01/flutter_minigame/issues).

## License

MIT, see [LICENSE](LICENSE).