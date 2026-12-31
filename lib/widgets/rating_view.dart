import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/review.dart';
import '../utils/formatters.dart';

/// Điểm trung bình, ví dụ "★ 4,5 (12)".
class RatingLabel extends StatelessWidget {
  const RatingLabel(this.rating, {super.key});

  final Rating rating;

  @override
  Widget build(BuildContext context) => rating.count == 0
      ? const Text('Chưa có đánh giá')
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 18, color: Colors.amber),
            const SizedBox(width: 4),
            Text('${rating.average.toStringAsFixed(1).replaceAll('.', ',')} '
                '(${rating.count})'),
          ],
        );
}

/// Hàng 5 sao của một đánh giá.
class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key});

  final int stars;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$stars trên 5 sao',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(i <= stars ? Icons.star : Icons.star_border,
                  size: 18, color: Colors.amber),
          ],
        ),
      );
}

/// Một bình luận của khách.
class ReviewTile extends StatelessWidget {
  const ReviewTile(this.review, {super.key});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final customer = AppScope.of(context).customerOf(review.customerId);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(customer?.name ?? 'Khách'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StarRow(review.stars),
          if (review.comment.isNotEmpty) Text(review.comment),
        ],
      ),
      trailing: Text(formatDate(review.createdAt)),
    );
  }
}
