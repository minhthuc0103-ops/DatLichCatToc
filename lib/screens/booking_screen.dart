import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/barber.dart';
import '../models/booking.dart';
import '../models/service.dart';
import '../utils/formatters.dart';
import '../widgets/section_title.dart';

/// Đặt lịch: chọn dịch vụ, thợ, ngày, giờ rồi xác nhận.
/// Có [editing] thì là đổi lịch đó.
class BookingScreen extends StatefulWidget {
  const BookingScreen(
      {super.key, this.initialService, this.initialBarber, this.editing});

  final Booking? editing;

  final Service? initialService;
  final Barber? initialBarber;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  /// Số ngày cho đặt trước, tính cả hôm nay.
  static const _daysAhead = 7;

  late Service? _service = widget.editing?.service ?? widget.initialService;
  late Barber? _barber = widget.editing?.barber ?? widget.initialBarber;
  late DateTime? _day = widget.editing == null
      ? null
      : DateUtils.dateOnly(widget.editing!.start);
  DateTime? _start;
  bool _saving = false;

  /// Đổi dịch vụ/thợ/ngày thì giờ đã chọn có thể không còn hợp lệ, nên bỏ chọn.
  void _change(VoidCallback update) => setState(() {
        update();
        _start = null;
      });

  Future<void> _confirm() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);

    final app = AppScope.of(context);
    final editing = widget.editing;

    String message;
    var ok = false;
    try {
      ok = editing == null
          ? await app.book(_service!, _barber!, _start!)
          : await app.reschedule(editing, _service!, _barber!, _start!);
      message = ok
          ? '${editing == null ? 'Đã đặt' : 'Đã đổi'} lịch, chờ thợ xác nhận'
          : 'Giờ này vừa kín, chọn giờ khác nhé';
    } catch (_) {
      message = 'Không lưu được lịch hẹn, thử lại nhé';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (!mounted) return;
    if (ok) {
      navigator.pop();
    } else {
      setState(() {
        _saving = false;
        _start = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final today = app.now();
    // Dịch vụ hoặc thợ của lịch cũ có thể đã bị chủ tiệm xoá, khi đó chọn lại.
    final service = app.services.where((s) => s.id == _service?.id).firstOrNull;
    final barber = app.barbers.where((b) => b.id == _barber?.id).firstOrNull;
    final day = _day;

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.editing == null ? 'Đặt lịch' : 'Đổi lịch')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SectionTitle('1. Dịch vụ'),
          _chips([
            for (final s in app.services)
              ChoiceChip(
                label: Text('${s.name}, ${formatPrice(s.price)}'),
                selected: s.id == service?.id,
                onSelected: (_) => _change(() => _service = s),
              ),
          ]),
          const SectionTitle('2. Thợ'),
          _chips([
            for (final b in app.barbers)
              ChoiceChip(
                label: Text(b.name),
                tooltip: b.specialty,
                selected: b.id == barber?.id,
                onSelected: (_) => _change(() => _barber = b),
              ),
          ]),
          const SectionTitle('3. Ngày'),
          _chips([
            for (var i = 0; i < _daysAhead; i++)
              _dayChip(DateTime(today.year, today.month, today.day + i)),
          ]),
          const SectionTitle('4. Giờ'),
          if (service == null || barber == null || day == null)
            const Text('Chọn dịch vụ, thợ và ngày để xem giờ trống.')
          else
            _chips([
              for (final slot in app.slotsFor(service, barber, day,
                  ignoreId: widget.editing?.id))
                ChoiceChip(
                  label: Text(formatTime(slot.start)),
                  selected: slot.start == _start,
                  onSelected: slot.available
                      ? (_) => setState(() => _start = slot.start)
                      : null,
                ),
            ]),
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _start == null ||
                  service == null ||
                  barber == null ||
                  _saving
              ? null
              : _confirm,
          child: const Text('Xác nhận'),
        ),
      ),
    );
  }

  Widget _dayChip(DateTime d) => ChoiceChip(
        label: Text(formatDay(d)),
        selected: d == _day,
        onSelected: (_) => _change(() => _day = d),
      );

  Widget _chips(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 4, children: children);
}
