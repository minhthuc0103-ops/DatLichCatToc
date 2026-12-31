import 'package:dat_lich_cat_toc/app_controller.dart';
import 'package:dat_lich_cat_toc/data/sample_data.dart';
import 'package:dat_lich_cat_toc/main.dart';
import 'package:dat_lich_cat_toc/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Đã đăng nhập, đồng hồ đứng ở thứ hai 05/01/2026, 10:10.
Future<AppController> makeController() async {
  final app = await openApp();
  await signUp(app, adminPhone);
  return app;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Chuyển được giữa các tab', (tester) async {
    await tester.pumpWidget(BarberApp(controller: await makeController()));
    expect(find.text('Đặt lịch ngay'), findsOneWidget);

    await tester.tap(find.text('Lịch hẹn'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn chưa đặt lịch nào'), findsOneWidget);

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng xuất'), findsOneWidget);
  });

  testWidgets('Đặt lịch rồi huỷ', (tester) async {
    // Cỡ màn hình điện thoại để bắt lỗi tràn giao diện.
    usePhoneScreen(tester);

    final app = await makeController();
    await tester.pumpWidget(BarberApp(controller: app));
    await tester.tap(find.text('Đặt lịch ngay'));
    await tester.pumpAndSettle();

    for (final label in ['Cắt tóc nam, 80.000đ', 'Thợ A', 'T3 06/01', '09:30']) {
      final chip = find.widgetWithText(ChoiceChip, label);
      await tester.scrollUntilVisible(chip, 100,
          scrollable: find.byType(Scrollable).last);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();

    expect(find.text('Đã đặt lịch, chờ thợ xác nhận'), findsOneWidget);
    expect(app.bookings.single.start, DateTime(2026, 1, 6, 9, 30));

    await tester.tap(find.text('Lịch hẹn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Huỷ lịch'));
    await tester.pumpAndSettle();
    expect(find.text('Đã huỷ'), findsOneWidget);
  });

  test('Quy tắc khung giờ', () async {
    final app = await makeController();
    final cut = sampleServices[0]; // 30 phút
    final perm = sampleServices[2]; // 90 phút
    final a = sampleBarbers[0];
    final b = sampleBarbers[1];
    DateTime at(int h, [int m = 0]) => DateTime(2026, 1, 5, h, m);

    expect(app.isAvailable(cut, a, at(10)), isFalse, reason: 'đã qua giờ');
    expect(app.isAvailable(perm, a, at(18, 30)), isTrue);
    expect(app.isAvailable(perm, a, at(19)), isFalse, reason: 'quá giờ đóng cửa');

    expect(await app.book(perm, a, at(13)), isTrue);
    expect(await app.book(cut, a, at(14)), isFalse, reason: 'thợ đang bận');
    expect(app.isAvailable(perm, a, at(12)), isFalse, reason: 'đè lịch sau');
    expect(app.isAvailable(cut, a, at(14, 30)), isTrue, reason: 'nối tiếp');
    expect(app.isAvailable(cut, b, at(14)), isTrue, reason: 'thợ khác');

    await app.cancel(app.bookings.single);
    expect(app.isAvailable(cut, a, at(14)), isTrue, reason: 'lịch đã huỷ');
  });

  test('Định dạng giá và ngày', () {
    expect(formatPrice(1200000), '1.200.000đ');
    expect(formatPrice(500), '500đ');
    expect(formatDay(DateTime(2026, 1, 4)), 'CN 04/01');
  });
}
