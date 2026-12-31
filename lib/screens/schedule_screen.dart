import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/booking.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_submit.dart';

/// Lịch làm việc. Thợ chỉ thấy lịch của mình, chủ tiệm xem được mọi thợ.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  /// Thợ mà chủ tiệm đang lọc, null là tất cả.
  String? _barberId;

  /// Số ngày lệch so với hôm nay.
  int _dayOffset = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final isAdmin = app.auth.isAdmin;
    final ownId = app.auth.currentUser?.barberId;
    // Vừa đăng xuất hoặc không phải thợ.
    if (!isAdmin && ownId == null) return const SizedBox.shrink();

    final barberId = isAdmin ? _barberId : ownId;
    final mine = app.allBookings
        .where((b) => barberId == null || b.barber.id == barberId)
        .toList();
    final pending = mine.where(app.canConfirm).toList();
    final now = app.now();
    final day = DateTime(now.year, now.month, now.day + _dayOffset);
    final today = mine
        .where((b) => DateUtils.isSameDay(b.start, day))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lịch làm việc'),
          bottom: TabBar(tabs: [
            const Tab(text: 'Theo ngày'),
            Tab(text: 'Cần xác nhận (${pending.length})'),
          ]),
        ),
        body: Column(
          children: [
            if (isAdmin) _barberPicker(app),
            Expanded(
              child: TabBarView(children: [
                Column(children: [
                  _dayPicker(day),
                  Expanded(child: _list(today, 'Không có lịch trong ngày này')),
                ]),
                _list(pending, 'Không có lịch nào cần xác nhận'),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barberPicker(AppController app) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(
          spacing: 8,
          children: [
            for (final (id, name) in [
              (null, 'Tất cả thợ'),
              for (final b in app.barbers) (b.id, b.name),
            ])
              ChoiceChip(
                label: Text(name),
                selected: id == _barberId,
                onSelected: (_) => setState(() => _barberId = id),
              ),
          ],
        ),
      );

  Widget _dayPicker(DateTime day) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Ngày trước',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _dayOffset--),
          ),
          TextButton(
            onPressed: () => setState(() => _dayOffset = 0),
            child: Text(_dayOffset == 0
                ? 'Hôm nay, ${formatDay(day)}'
                : formatDay(day)),
          ),
          IconButton(
            tooltip: 'Ngày sau',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() => _dayOffset++),
          ),
        ],
      );

  Widget _list(List<Booking> bookings, String empty) => bookings.isEmpty
      ? Center(child: Text(empty))
      : ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (final b in bookings) _BookingCard(b, key: ValueKey(b.id)),
          ],
        );
}

class _BookingCard extends StatefulWidget {
  const _BookingCard(this.booking, {super.key});

  final Booking booking;

  @override
  State<_BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<_BookingCard> with FormSubmit {
  void _run(Future<String?> Function(Booking) action) =>
      submit(() => action(widget.booking), validate: false);

  Future<void> _reject(AppController app) async {
    final yes = await confirmAction(context,
        title: 'Từ chối lịch hẹn này?', action: 'Từ chối lịch');
    if (yes && mounted) _run(app.rejectBooking);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final b = widget.booking;
    final customer = app.customerOf(b.customerId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              '${formatTime(b.start)} đến ${formatTime(b.end)}, '
              '${formatDay(b.start)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('${b.service.name}, ${b.barber.name}'),
            Text(customer == null
                ? 'Khách'
                : '${customer.name}, ${customer.phone}'),
            Text(b.statusLabel(app.now())),
            if (app.canConfirm(b))
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: busy ? null : () => _reject(app),
                    child: const Text('Từ chối'),
                  ),
                  FilledButton(
                    onPressed: busy ? null : () => _run(app.confirmBooking),
                    child: const Text('Xác nhận'),
                  ),
                ],
              )
            else if (app.canComplete(b))
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: busy ? null : () => _run(app.completeBooking),
                  child: const Text('Hoàn thành'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
