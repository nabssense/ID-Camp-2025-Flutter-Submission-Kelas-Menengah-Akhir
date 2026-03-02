import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sushi_noi_restaurant_app/main.dart' as app;
import 'package:sushi_noi_restaurant_app/widget/card_restaurant.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Integration Testing', () {
    testWidgets('Pengujian Keseluruhan Aplikasi (End-to-End)', (
      WidgetTester tester,
    ) async {
      app.main();

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(
        find.textContaining('Mau makan di mana?', findRichText: true),
        findsOneWidget,
      );

      final firstRestaurant = find.byType(CardRestaurant).first;
      expect(firstRestaurant, findsOneWidget);
      await tester.tap(firstRestaurant);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('Detail Restoran'), findsOneWidget);

      final backButton = find.byType(IconButton).first;
      await tester.tap(backButton);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(
        find.textContaining('Mau makan di mana?', findRichText: true),
        findsOneWidget,
      );

      final searchHint = find.text('Cari restoran favoritmu').first;
      await tester.tap(searchHint);

      await tester.pumpAndSettle(const Duration(seconds: 2));

      final searchInput = find.byType(TextField).first;
      expect(searchInput, findsOneWidget);

      await tester.enterText(searchInput, 'Melting Pot');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      await tester.pumpAndSettle(const Duration(seconds: 4));

      expect(
        find.textContaining('Kamu lagi cari', findRichText: true),
        findsOneWidget,
      );
      expect(find.byType(CardRestaurant), findsWidgets);
    });
  });
}
