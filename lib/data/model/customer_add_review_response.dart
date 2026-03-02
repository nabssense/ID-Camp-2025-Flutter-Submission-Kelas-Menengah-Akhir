import 'package:sushi_noi_restaurant_app/data/model/customer_review.dart';

class CustomerAddReviewResponse {
  final bool error;
  final String message;
  final List<CustomerReview> customerReviews;

  CustomerAddReviewResponse({
    required this.error,
    required this.message,
    required this.customerReviews,
  });

  factory CustomerAddReviewResponse.fromJson(Map<String, dynamic> json) {
    return CustomerAddReviewResponse(
      error: json['error'] as bool,
      message: json['message'] as String,
      customerReviews: (json['customerReviews'] as List<dynamic>)
          .map((e) => CustomerReview.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
