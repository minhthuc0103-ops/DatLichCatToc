/// Đánh giá của khách sau khi cắt xong. Mỗi lịch hẹn có tối đa một đánh giá.
class Review {
  const Review({
    required this.bookingId,
    required this.customerId,
    required this.serviceId,
    required this.barberId,
    required this.stars,
    required this.comment,
    required this.createdAt,
  });

  final String bookingId;
  final String customerId;
  final String serviceId;
  final String barberId;

  /// Từ 1 đến 5.
  final int stars;

  /// Có thể để trống.
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'bookingId': bookingId,
        'customerId': customerId,
        'serviceId': serviceId,
        'barberId': barberId,
        'stars': stars,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        bookingId: json['bookingId'] as String,
        customerId: json['customerId'] as String,
        serviceId: json['serviceId'] as String,
        barberId: json['barberId'] as String,
        stars: json['stars'] as int,
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Điểm trung bình và số lượt đánh giá.
class Rating {
  const Rating(this.average, this.count);

  factory Rating.of(Iterable<Review> reviews) {
    if (reviews.isEmpty) return const Rating(0, 0);
    final total = reviews.fold(0, (sum, r) => sum + r.stars);
    return Rating(total / reviews.length, reviews.length);
  }

  final double average;
  final int count;
}
