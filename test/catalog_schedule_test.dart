import 'package:dat_lich_cat_toc/app_controller.dart';
import 'package:dat_lich_cat_toc/data/sample_data.dart';
import 'package:dat_lich_cat_toc/main.dart';
import 'package:dat_lich_cat_toc/models/account.dart';
import 'package:dat_lich_cat_toc/models/booking.dart';
import 'package:dat_lich_cat_toc/models/service.dart';
import 'package:dat_lich_cat_toc/utils/search.dart';
import 'package:dat_lich_cat_toc/widgets/catalog_tiles.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const barberPhone = '0900000003';

/// Chủ tiệm, khách và một thợ gắn với "Thợ A". Đang đăng nhập bằng khách.
Future<AppController> openShop(FakeClock clock) async {
  final app = await openApp(clock: clock);
  await signUp(app, adminPhone);
  await signUp(app, barberPhone, name: 'Anh Thợ');
  final barber = app.auth.currentUser!;
  await app.auth.login(adminPhone, testPassword);
  await app.auth.setRole(barber, Role.barber, barberId: 'tho-1');
  await signUp(app, customerPhone, name: 'Bạn Khách');
  return app;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final cut = sampleServices[0]; // 30 phút
  final barberA = sampleBarbers[0];
  final barberB = sampleBarbers[1];
  final start = DateTime(2026, 1, 5, 14);

  test('Thợ xác nhận, hoàn thành, khách đánh giá, còn sau khi mở lại',
      () async {
    final clock = FakeClock();
    var app = await openShop(clock);
    expect(await app.book(cut, barberA, start), isTrue);
    Booking b() => app.allBookings.single;
    expect(b().status, BookingStatus.pending);

    // Khách không tự xác nhận được, chưa cắt thì chưa đánh giá được.
    expect(() => app.confirmBooking(b()), throwsStateError);
    expect(app.canReview(b()), isFalse);

    await app.auth.login(barberPhone, testPassword);
    expect(await app.completeBooking(b()), isNotNull, reason: 'chưa xác nhận');
    expect(await app.confirmBooking(b()), isNull);
    expect(await app.rejectBooking(b()), isNotNull, reason: 'đã xác nhận');
    expect(await app.completeBooking(b()), isNotNull, reason: 'chưa tới giờ');
    clock.time = start;
    expect(await app.completeBooking(b()), isNull);
    expect(await app.addReview(b(), 5, ''), isNotNull,
        reason: 'không phải khách của lịch');

    await app.auth.login(customerPhone, testPassword);
    expect(() => app.cancel(b()), throwsStateError, reason: 'đã cắt xong');
    expect(await app.addReview(b(), 0, ''), isNotNull);
    expect(await app.addReview(b(), 4, ' Đẹp '), isNull);
    expect(await app.addReview(b(), 5, ''), isNotNull, reason: 'chỉ một lần');

    app = await openApp(clock: clock);
    expect(b().status, BookingStatus.completed);
    expect(app.reviewsOfService(cut.id).single.comment, 'Đẹp');
    expect(app.ratingOfBarber(barberA.id).average, 4);
    expect(app.ratingOfBarber(barberB.id).count, 0);
  });

  test('Từ chối thì trả lại giờ, thợ khác không can thiệp được', () async {
    final app = await openShop(FakeClock());
    await app.book(cut, barberB, start);
    final other = app.bookings.single;
    await app.auth.login(barberPhone, testPassword);
    expect(() => app.rejectBooking(other), throwsStateError);

    // Thợ B chưa có tài khoản nên chủ tiệm xử lý thay.
    await app.auth.login(adminPhone, testPassword);
    expect(app.isAvailable(cut, barberB, start), isFalse);
    expect(await app.rejectBooking(other), isNull);
    expect(app.isAvailable(cut, barberB, start), isTrue);

    await app.auth.login(customerPhone, testPassword);
    expect(app.nextBooking, isNull);
    // `other` là bản cũ, vẫn ghi trạng thái chờ.
    expect(() => app.cancel(other), throwsStateError);
    expect(app.bookings.single.status, BookingStatus.rejected);
  });

  test('Quá giờ mà chưa xác nhận là quá hạn', () async {
    final clock = FakeClock();
    final app = await openShop(clock);
    await app.book(cut, barberA, start);
    clock.time = start.add(const Duration(minutes: 30));
    final b = app.bookings.single;
    expect(b.statusLabel(clock.time), 'Quá hạn');
    await app.auth.login(barberPhone, testPassword);
    expect(await app.confirmBooking(b), isNotNull);
  });

  test('Thợ không tự đánh giá mình', () async {
    final clock = FakeClock();
    final app = await openShop(clock);
    await app.auth.login(barberPhone, testPassword);
    await app.book(cut, barberA, start);
    await app.confirmBooking(app.bookings.single);
    clock.time = start;
    await app.completeBooking(app.bookings.single);
    expect(app.canReview(app.bookings.single), isFalse);
  });

  test('Tìm không dấu, dịch vụ cũ chưa có mô tả vẫn đọc được', () {
    expect(matchesSearch('Nhuộm tóc', 'nhuom'), isTrue);
    expect(matchesSearch('Nhuộm tóc', ' TÓC nhuộm '), isTrue);
    expect(matchesSearch('Đường viền', 'duong'), isTrue);
    expect(matchesSearch('Uốn', 'uo\u0302\u0301n'), isTrue,
        reason: 'dấu viết tách rời');
    expect(matchesSearch('Uốn tóc', 'cắt'), isFalse);
    expect(matchesSearch('Uốn tóc', ''), isTrue);
    expect(
        Service.fromJson({'id': 'a', 'name': 'A', 'price': 1, 'minutes': 1})
            .description,
        '');
  });

  /// Không dùng ensureVisible: nó kéo luôn TabBarView sang tab khác.
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Tìm và lọc dịch vụ, thợ rồi mở chi tiết để đặt',
      (tester) async {
    usePhoneScreen(tester);
    final app = await openShop(FakeClock());
    await tester.pumpWidget(BarberApp(controller: app));

    await tap(tester, find.byTooltip('Tìm dịch vụ'));
    expect(find.byType(ServiceTile), findsNWidgets(4));
    await tap(tester, find.text('Trên 300k'));
    expect(find.byType(ServiceTile), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'nhuom');
    await tester.pumpAndSettle();
    expect(find.byType(ServiceTile), findsOneWidget);
    await tap(tester, find.text('Dưới 100k'));
    expect(find.text('Không tìm thấy kết quả nào'), findsOneWidget);
    await tap(tester, find.text('Trên 300k'));
    await tap(tester, find.text('Nhuộm tóc'));
    expect(find.text('120 phút'), findsOneWidget);
    await tap(tester, find.text('Đặt dịch vụ này'));
    expect(
        tester
            .widget<ChoiceChip>(
                find.widgetWithText(ChoiceChip, 'Nhuộm tóc, 400.000đ'))
            .selected,
        isTrue);
    for (var i = 0; i < 3; i++) {
      await tap(tester, find.byType(BackButton));
    }

    await tester.scrollUntilVisible(find.byTooltip('Tìm thợ'), 100,
        scrollable: find.byType(Scrollable).first);
    await tap(tester, find.byTooltip('Tìm thợ'));
    await tester.enterText(find.byType(TextField), 'uon');
    await tester.pumpAndSettle();
    expect(find.byType(BarberTile), findsOneWidget);
    await tap(tester, find.text('Từ 4 sao'));
    expect(find.byType(BarberTile), findsNothing);
    await tap(tester, find.text('Tất cả'));
    await tap(tester, find.text('Thợ B'));
    expect(find.text('Hồ sơ thợ'), findsOneWidget);
    await tap(tester, find.text('Đặt lịch với thợ này'));
    expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Thợ B'))
            .selected,
        isTrue);
  });

  testWidgets('Cuộn xa rồi quay lại vẫn còn chữ đã tìm', (tester) async {
    usePhoneScreen(tester);
    final app = await openShop(FakeClock());
    await app.auth.login(adminPhone, testPassword);
    for (var i = 0; i < 30; i++) {
      await app.saveService(
          Service(id: 's$i', name: 'Cắt kiểu $i', price: 50000, minutes: 30));
    }
    await tester.pumpWidget(BarberApp(controller: app));
    await tap(tester, find.byTooltip('Tìm dịch vụ'));
    await tester.enterText(find.byType(TextField), 'cat');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    final list = find.byType(ListView).last;
    await tester.drag(list, const Offset(0, -2500));
    await tester.pumpAndSettle();
    await tester.drag(list, const Offset(0, 2500));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'cat'), findsOneWidget);
  });

  testWidgets('Thợ xử lý lịch trên màn hình, khách gửi đánh giá',
      (tester) async {
    usePhoneScreen(tester);
    final clock = FakeClock();
    final app = await openShop(clock);
    await app.book(cut, barberA, start);
    await app.book(cut, barberA, DateTime(2026, 1, 6, 9));
    await app.book(cut, barberB, start); // lịch của thợ khác
    await app.auth.login(barberPhone, testPassword);
    await tester.pumpWidget(BarberApp(controller: app));

    await tap(tester, find.text('Lịch làm việc'));
    expect(find.text('Bạn Khách, $customerPhone'), findsOneWidget);
    await tap(tester, find.text('Xác nhận'));
    expect(find.text('Đã xác nhận'), findsOneWidget);
    expect(find.text('Hoàn thành'), findsNothing);

    await tap(tester, find.text('Cần xác nhận (1)'));
    await tap(tester, find.text('Từ chối'));
    await tap(tester, find.text('Từ chối lịch'));
    expect(find.text('Không có lịch nào cần xác nhận'), findsOneWidget);

    clock.time = start;
    await tap(tester, find.text('Theo ngày'));
    await tap(tester, find.byTooltip('Ngày sau'));
    expect(find.text('Bị từ chối'), findsOneWidget);
    await tap(tester, find.byTooltip('Ngày trước'));
    await tap(tester, find.text('Hoàn thành'));

    await app.auth.login(customerPhone, testPassword);
    await tester.pumpAndSettle();
    expect(find.text('Lịch làm việc'), findsNothing);
    await tap(tester, find.text('Lịch hẹn'));
    await tap(tester, find.text('Đánh giá'));
    await tap(tester, find.byTooltip('4 sao'));
    await tester.enterText(find.byType(TextFormField), 'Cắt đẹp');
    await tap(tester, find.text('Gửi đánh giá'));
    expect(find.text('Đánh giá'), findsNothing);

    await tap(tester, find.text('Trang chủ'));
    await tap(tester, find.text('Cắt tóc nam').last);
    expect(find.text('Cắt đẹp'), findsOneWidget);
    expect(find.text('4,0 (1)'), findsOneWidget);
  });

  testWidgets('Chủ tiệm xem lịch của từng thợ', (tester) async {
    usePhoneScreen(tester);
    final app = await openShop(FakeClock());
    await app.book(cut, barberB, start);
    await app.auth.login(adminPhone, testPassword);
    await tester.pumpWidget(BarberApp(controller: app));
    await tap(tester, find.text('Quản lý'));
    await tap(tester, find.text('Lịch làm việc của thợ'));
    expect(find.text('Cắt tóc nam, Thợ B'), findsOneWidget);
    await tap(tester, find.text('Thợ A'));
    expect(find.text('Không có lịch trong ngày này'), findsOneWidget);
  });
}
