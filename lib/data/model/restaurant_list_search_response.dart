import 'package:sushi_noi_restaurant_app/data/model/restaurant.dart';

class RestaurantListSearchResponse {
  final bool error;
  final int founded;
  final List<Restaurant> restaurants;

  RestaurantListSearchResponse({
    required this.error,
    required this.founded,
    required this.restaurants,
  });

  factory RestaurantListSearchResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantListSearchResponse(
      error: json['error'] as bool,
      founded: json['founded'] as int,
      restaurants: (json['restaurants'] as List<dynamic>)
          .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
