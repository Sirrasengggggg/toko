class Review {
  final String productId;
  final String userEmail;
  final String username;
  final String comment;
  final int rating;
  final DateTime createdAt;

  Review({
    required this.productId,
    required this.userEmail,
    required this.username,
    required this.comment,
    required this.rating,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'userEmail': userEmail,
      'username': username,
      'comment': comment,
      'rating': rating,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Review.fromMap(Map map) {
    return Review(
      productId: map['productId'] as String,
      userEmail: map['userEmail'] as String,
      username: map['username'] as String,
      comment: map['comment'] as String,
      rating: map['rating'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
