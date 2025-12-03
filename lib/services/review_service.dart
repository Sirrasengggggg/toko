import 'package:hive_flutter/hive_flutter.dart';
import '../models/review.dart';

class ReviewService {
  Box get _box => Hive.box('reviews');

  List<Review> getReviews(String productId) {
    final data = _box.get(productId, defaultValue: []) as List;
    return data
        .map((e) => Review.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> upsertReview(Review review) async {
    final list = getReviews(review.productId);

    final idx = list.indexWhere((r) => r.userEmail == review.userEmail);

    if (idx != -1) {
      list[idx] = review;
    } else {
      list.add(review);
    }

    await _box.put(review.productId, list.map((e) => e.toMap()).toList());
  }

  Future<void> deleteReview(String productId, String userEmail) async {
    final list = getReviews(productId);
    list.removeWhere((r) => r.userEmail == userEmail);

    await _box.put(productId, list.map((e) => e.toMap()).toList());
  }
}
