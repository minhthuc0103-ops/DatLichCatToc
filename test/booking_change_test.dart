import 'package:dat_lich_cat_toc/main.dart';
import 'package:dat_lich_cat_toc/models/booking.dart';
import 'package:dat_lich_cat_toc/services/reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Đổi lịch: bỏ qua chính nó, chặn trùng, quay về chờ xác nhận', () async {
    final app = await openApp();
    await signUp(app, adminPhone);
    final service = app.services.first;
    final barber = app.barbers.first;
    final other = app.barbers[1];
    final nine = DateTime(2026, 1, 6, 9);
    final eleven = DateTime(2026, 1, 6, 11);

    expect(await app.book(service, barber, nine), isTrue);
    expect(await app.book(service, barber, eleven), isTrue);
    final first = app.bookings.first;

    // Đổi sang giờ của lịch kia thì bị chặn.
    expect(await app.reschedule(first, service, barber, eleven), isFalse);
    // Giữ giờ cũ, đổi thợ: được.
    await app.confirmBooking(first);
    expect(await app.reschedule(first, service, other, nine), isTrue);

    final changed = app.bookings.firstWhere((b) => b.id == first.id);
    expect(changed.barber.id, other.id);
    expect(changed.status, BookingStatus.pending);
    expect(app.bookings, hasLength(2));

    // Lịch đã huỷ thì không đổi được.
    await app.cancel(changed);
    expect(await app.reschedule(changed, service, barber, nine), isFalse);
  });

  testWidgets('Mở chi tiết rồi đổi giờ', (tester) async {
    usePhoneScreen(tester);
    final app = await openApp();
    await signUp(app, adminPhone);
    await app.book(
        app.services.first, app.barbers.first, DateTime(2026, 1, 6, 9));
    await tester.pumpWidget(BarberApp(controller: app));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lịch hẹn'));
    await tester.pumpAndSettle();
    await tester.tap(
        find.text('${app.services.first.name}, ${app.barbers.first.name}'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết lịch hẹn'), findsOneWidget);

    await tester.tap(find.text('Đổi lịch'));
    await tester.pumpAndSettle();
    final slot = find.widgetWithText(ChoiceChip, '14:00');
    await tester.scrollUntilVisible(slot, 200,
        scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(slot);
    await tester.pumpAndSettle();
    await tester.tap(slot);
    await tester.pump();
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();

    expect(app.bookings.single.start, DateTime(2026, 1, 6, 14));
    expect(find.textContaining('14:00'), findsOneWidget);
  });

  test('Lịch nhắc đi theo lịch hẹn', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final sent = <List<Object?>>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderService.channel, (call) async {
      sent.add(call.arguments as List<Object?>);
      return null;
    });
    final app = await openApp(reminders: const ReminderService());
    await signUp(app, adminPhone);
    final start = DateTime(2026, 1, 6, 9);

    await app.book(app.services.first, app.barbers.first, start);
    await pumpEventQueue();
    final item = sent.last.single as Map;
    expect(item['at'],
        start.subtract(ReminderService.before).millisecondsSinceEpoch);

    await app.cancel(app.bookings.single);
    await pumpEventQueue();
    expect(sent.last, isEmpty);
  });
}
