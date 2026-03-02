import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sushi_noi_restaurant_app/data/api/api_services.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant_list_response.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant.dart';
import 'package:sushi_noi_restaurant_app/data/static/restaurant_list_result_state.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_list_provider.dart';

class MockApiServices extends Mock implements ApiServices {}

void main() {
  late RestaurantListProvider provider;
  late MockApiServices mockApiServices;

  setUp(() {
    mockApiServices = MockApiServices();
    provider = RestaurantListProvider(mockApiServices);
  });

  group('RestaurantListProvider Unit Testing', () {
    test('Memastikan state awal provider harus didefinisikan (None State)', () {
      expect(provider.resultState, isA<RestaurantListNoneState>());
    });

    test(
      'Memastikan harus mengembalikan daftar restoran ketika pengambilan data API berhasil',
      () async {
        final mockResponse = RestaurantListResponse(
          error: false,
          message: 'success',
          count: 1,
          restaurants: [
            Restaurant(
              id: '1',
              name: 'Sushi Noi',
              description: 'Enak',
              pictureId: '1',
              city: 'Jakarta',
              rating: 4.8,
            ),
          ],
        );
        when(
          () => mockApiServices.getRestaurantList(),
        ).thenAnswer((_) async => mockResponse);

        await provider.fetchRestaurantList();

        expect(provider.resultState, isA<RestaurantListLoadedState>());
        final state = provider.resultState as RestaurantListLoadedState;
        expect(state.restaurants.length, 1);
        expect(state.restaurants[0].name, 'Sushi Noi');
      },
    );

    test(
      'Memastikan harus mengembalikan kesalahan ketika pengambilan data API gagal',
      () async {
        when(
          () => mockApiServices.getRestaurantList(),
        ).thenThrow(Exception('Gagal memuat api'));

        await provider.fetchRestaurantList();

        expect(provider.resultState, isA<RestaurantListErrorState>());
        final state = provider.resultState as RestaurantListErrorState;
        expect(state.message, contains('Gagal memuat api'));
      },
    );
  });
}
