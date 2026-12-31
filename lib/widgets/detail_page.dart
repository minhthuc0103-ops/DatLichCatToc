import 'package:material_ui/material_ui.dart';

import '../models/review.dart';
import 'rating_view.dart';
import 'section_title.dart';

/// Khung chung cho chi tiết dịch vụ và hồ sơ thợ: thông tin, đánh giá và nút
/// đặt lịch ở dưới.
class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.title,
    required this.icon,
    required this.name,
    required this.info,
    required this.reviews,
    required this.bookLabel,
    required this.bookingScreen,
  });

  final String title;
  final IconData icon;
  final String name;
  final List<Widget> info;
  final List<Review> reviews;
  final String bookLabel;
  final Widget bookingScreen;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CircleAvatar(radius: 40, child: Icon(icon, size: 40)),
            const SizedBox(height: 12),
            Text(name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Center(child: RatingLabel(Rating.of(reviews))),
            const SizedBox(height: 8),
            ...info,
            const SectionTitle('Đánh giá của khách'),
            if (reviews.isEmpty)
              const Text('Chưa có bình luận nào')
            else
              for (final r in reviews) ReviewTile(r),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => bookingScreen)),
            child: Text(bookLabel),
          ),
        ),
      );
}

/// Hiện khi chủ tiệm đã xoá dịch vụ hoặc thợ đang xem.
class RemovedPage extends StatelessWidget {
  const RemovedPage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(), body: Center(child: Text(message)));
}
