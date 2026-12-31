import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/booking.dart';
import '../utils/formatters.dart';
import '../widgets/form_submit.dart';

/// Khách chấm sao và bình luận cho lịch đã cắt xong.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.booking});

  final Booking booking;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> with FormSubmit {
  final _comment = TextEditingController();
  int _stars = 0;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _done() {
    showMessage(context, 'Cảm ơn bạn đã đánh giá');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final b = widget.booking;

    return FormPage(
      title: 'Đánh giá',
      formKey: formKey,
      children: [
        Text('${b.service.name}, ${b.barber.name}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge),
        Text('${formatTime(b.start)} ${formatDay(b.start)}',
            textAlign: TextAlign.center),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                tooltip: '$i sao',
                iconSize: 36,
                color: Colors.amber,
                icon: Icon(i <= _stars ? Icons.star : Icons.star_border),
                onPressed: () => setState(() => _stars = i),
              ),
          ],
        ),
        TextFormField(
          controller: _comment,
          minLines: 3,
          maxLines: 6,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Bình luận (không bắt buộc)',
            border: OutlineInputBorder(),
          ),
        ),
        FilledButton(
          onPressed: busy || _stars == 0
              ? null
              : () => submit(() => app.addReview(b, _stars, _comment.text),
                  onSuccess: _done),
          child: const Text('Gửi đánh giá'),
        ),
      ],
    );
  }
}
