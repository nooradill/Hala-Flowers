import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloom_shop/main.dart';
import 'package:bloom_shop/flower.dart';

void main() {
  test(
    'The catalogue contains 40 flowers with valid prices and balanced sample stock',
    () {
      expect(flowers.length, 40);
      expect(flowers.where((flower) => flower.available).length, 20);
      for (final flower in flowers) {
        expect(flower.price, inInclusiveRange(3000, 7000));
        expect(flower.image, startsWith('assets/'));
      }
    },
  );
  testWidgets('The home screen displays the flower shop', (tester) async {
    await tester.pumpWidget(const BloomApp());
    expect(find.text('Hala Flowers'), findsOneWidget);
    expect(find.text('Rose'), findsOneWidget);
    expect(find.text('Tulip'), findsOneWidget);
    expect(find.byTooltip('Shopping cart'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'tulip');
    await tester.pumpAndSettle();
    expect(find.text('Rose'), findsNothing);
    expect(find.text('Tulip'), findsOneWidget);
  });
}
