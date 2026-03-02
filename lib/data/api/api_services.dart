import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sushi_noi_restaurant_app/data/model/customer_add_review_response.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant_list_response.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant_detail_response.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant_list_search_response.dart';

class ApiServices {
  static const String baseUrl = 'https://restaurant-api.dicoding.dev/';

  Future<RestaurantListResponse> getRestaurantList() async {
    final response = await http.get(Uri.parse("$baseUrl/list"));

    if (response.statusCode == 200) {
      return RestaurantListResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load restaurant list');
    }
  }

  Future<RestaurantDetailResponse> getRestaurantDetail(String id) async {
    final response = await http.get(Uri.parse("$baseUrl/detail/$id"));

    if (response.statusCode == 200) {
      return RestaurantDetailResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load restaurant detail');
    }
  }

  Future<RestaurantListSearchResponse> getRestaurantListSearch(
    String query,
  ) async {
    final response = await http.get(Uri.parse("$baseUrl/search?q=$query"));

    if (response.statusCode == 200) {
      return RestaurantListSearchResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load restaurant list');
    }
  }

  Future<CustomerAddReviewResponse> addCustomerReview({
    required String id,
    required String name,
    required String review,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/review"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id, 'name': name, 'review': review}),
    );

    if (response.statusCode == 200) {
      return CustomerAddReviewResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add customer review');
    }
  }
}
