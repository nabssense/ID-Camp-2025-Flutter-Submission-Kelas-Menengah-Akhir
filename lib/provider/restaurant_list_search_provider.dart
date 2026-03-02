import 'package:flutter/widgets.dart';
import 'package:sushi_noi_restaurant_app/data/api/api_services.dart';
import 'package:sushi_noi_restaurant_app/data/static/restaurant_list_search_result_state.dart';

class RestaurantListSearchProvider extends ChangeNotifier {
  final ApiServices _apiServices;

  RestaurantListSearchProvider(this._apiServices);

  RestaurantListSearchResultState _resultState =
      RestaurantListSearchNoneState();
  RestaurantListSearchResultState get resultState => _resultState;

  Future<void> fetchRestaurantListSearch(String query) async {
    try {
      _resultState = RestaurantListSearchLoadingState();
      notifyListeners();
      final result = await _apiServices.getRestaurantListSearch(query);

      if (result.error) {
        _resultState = RestaurantListSearchErrorState(
          'Maaf ada masalah dalam pencarian restoran',
        );
        notifyListeners();
      } else if (result.founded == 0) {
        _resultState = RestaurantListSearchNoneState();
        notifyListeners();
      } else {
        _resultState = RestaurantListSearchLoadedState(result.restaurants);
        notifyListeners();
      }
    } on Exception catch (e) {
      _resultState = RestaurantListSearchErrorState(e.toString());
      notifyListeners();
    }
  }
}
