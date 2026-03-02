import 'package:sushi_noi_restaurant_app/data/model/restaurant.dart';

sealed class RestaurantListSearchResultState {}

class RestaurantListSearchNoneState extends RestaurantListSearchResultState {}

class RestaurantListSearchLoadingState
    extends RestaurantListSearchResultState {}

class RestaurantListSearchErrorState extends RestaurantListSearchResultState {
  final String message;

  RestaurantListSearchErrorState(this.message);
}

class RestaurantListSearchLoadedState extends RestaurantListSearchResultState {
  final List<Restaurant> restaurants;

  RestaurantListSearchLoadedState(this.restaurants);
}
