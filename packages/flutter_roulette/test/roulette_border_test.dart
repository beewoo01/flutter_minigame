import 'package:flutter/widgets.dart';
import 'package:flutter_roulette/flutter_roulette.dart';
import 'package:flutter_roulette/src/painting/roulette_border_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpWheel(WidgetTester tester, {RouletteBorder? border}) {
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RouletteWheel<String>(
            items: const ['a', 'b', 'c'],
            itemBuilder: (context, item, slot) => Text(item),
            onSpinRequested: () async => 'a',
            border: border,
          ),
        ),
      ),
    );
  }

  final borderFinder = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint && widget.painter is RouletteBorderPainter,
  );

  RouletteBorderPainter painter(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(borderFinder);
    return paint.painter! as RouletteBorderPainter;
  }

  testWidgets('border is hidden by default', (tester) async {
    await pumpWheel(tester);
    expect(borderFinder, findsNothing);
  });

  testWidgets('border is drawn when showBorder is true', (tester) async {
    await pumpWheel(tester, border: const RouletteBorder());
    expect(borderFinder, findsOneWidget);
    expect(painter(tester).width, 8);
  });

  testWidgets('no dots when dots is null', (tester) async {
    await pumpWheel(tester, border: const RouletteBorder());
    expect(painter(tester).dotCount, 0);
  });

  testWidgets('dots use the given couns', (tester) async {
    await pumpWheel(
      tester,
      border: const RouletteBorder(dots: RouletteBorderDots(count: 20)),
    );
    expect(painter(tester).dotCount, 20);
  });

  testWidgets('dots default to 12', (tester) async {
    await pumpWheel(
      tester,
      border: const RouletteBorder(dots: RouletteBorderDots()),
    );
    expect(painter(tester).dotCount, 12);
  });
}
