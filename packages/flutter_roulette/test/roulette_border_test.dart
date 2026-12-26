import 'package:flutter/widgets.dart';
import 'package:flutter_roulette/flutter_roulette.dart';
import 'package:flutter_roulette/src/painting/roulette_border_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpWheel(WidgetTester tester, {required bool showBorder}) {
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RouletteWheel<String>(
            items: const ['a', 'b', 'c'],
            itemBuilder: (context, item, slot) => Text(item),
            onSpinRequested: () async => 'a',
            showBorder: showBorder,
          ),
        ),
      ),
    );
  }

  final borderFinder = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint && widget.painter is RouletteBorderPainter,
  );

  testWidgets('border is hidden by default', (tester) async {
    await pumpWheel(tester, showBorder: false);
    expect(borderFinder, findsNothing);
  });

  testWidgets('border is drawn when showBorder is true', (tester) async {
    await pumpWheel(tester, showBorder: true);
    expect(borderFinder, findsOneWidget);
  });
}
