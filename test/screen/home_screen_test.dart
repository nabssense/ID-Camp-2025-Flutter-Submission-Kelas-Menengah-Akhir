import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant.dart';
import 'package:sushi_noi_restaurant_app/data/static/restaurant_list_result_state.dart';
import 'package:sushi_noi_restaurant_app/provider/lunch_notification_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_list_provider.dart';
import 'package:sushi_noi_restaurant_app/screen/home/home_screen.dart';
import 'package:network_image_mock/network_image_mock.dart';

class MockRestaurantListProvider extends Mock
    implements RestaurantListProvider {}

class MockLunchNotificationProvider extends Mock
    implements LunchNotificationProvider {}

void main() {
  late MockRestaurantListProvider mockRestaurantListProvider;
  late MockLunchNotificationProvider mockLunchNotificationProvider;

  setUp(() {
    mockRestaurantListProvider = MockRestaurantListProvider();
    mockLunchNotificationProvider = MockLunchNotificationProvider();

    when(
      () => mockRestaurantListProvider.fetchRestaurantList(),
    ).thenAnswer((_) async {});
  });

  Widget createTestWidget(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<RestaurantListProvider>.value(
          value: mockRestaurantListProvider,
        ),
        ChangeNotifierProvider<LunchNotificationProvider>.value(
          value: mockLunchNotificationProvider,
        ),
      ],
      child: MaterialApp(home: child),
    );
  }

  group('HomeScreen Widget Testing', () {
    testWidgets(
      'Memastikan harus mengembalikan daftar restoran ketika pengambilan data API berhasil',
      (WidgetTester tester) async {
        when(() => mockRestaurantListProvider.resultState).thenReturn(
          RestaurantListLoadedState([
            Restaurant(
              id: '1',
              name: 'Sushi Noi Widget Test',
              description: 'Desc',
              pictureId: '1',
              city: 'City',
              rating: 4.5,
            ),
          ]),
        );

        await mockNetworkImagesFor(() async {
          await tester.pumpWidget(createTestWidget(const HomeScreen()));
        });

        expect(find.text('Sushi Noi Widget Test'), findsOneWidget);
      },
    );

    testWidgets(
      'Memastikan harus mengembalikan kesalahan ketika pengambilan data API gagal',
      (WidgetTester tester) async {
        when(() => mockRestaurantListProvider.resultState).thenReturn(
          RestaurantListErrorState('Maaf, data restoran tidak dapat ditemukan'),
        );

        await mockNetworkImagesFor(() async {
          await tester.pumpWidget(createTestWidget(const HomeScreen()));
        });

        expect(
          find.text('Maaf, data restoran tidak dapat ditemukan'),
          findsOneWidget,
        );
      },
    );
  });
}
