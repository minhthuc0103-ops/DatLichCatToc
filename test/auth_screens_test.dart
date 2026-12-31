import 'package:dat_lich_cat_toc/main.dart';
import 'package:dat_lich_cat_toc/models/account.dart';
import 'package:dat_lich_cat_toc/widgets/app_text_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, Map<String, String> values) async {
    for (final MapEntry(:key, :value) in values.entries) {
      final field = find.byWidgetPredicate(
          (w) => w is AppTextField && w.label == key);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }
  }

  testWidgets('Tạo chủ tiệm, đăng xuất, quên mật khẩu, đăng nhập lại',
      (tester) async {
    usePhoneScreen(tester);
    final app = await openApp();
    await tester.pumpWidget(BarberApp(controller: app));
    expect(find.text('Tạo tài khoản chủ tiệm'), findsOneWidget);

    // Bỏ trống thì báo lỗi, không tạo tài khoản.
    await tap(tester, find.widgetWithText(FilledButton, 'Tạo tài khoản'));
    expect(find.text('Không được để trống'), findsWidgets);
    expect(app.auth.accounts, isEmpty);

    await fill(tester, {
      'Họ tên': 'Chủ Tiệm',
      'Số điện thoại': adminPhone,
      'Mật khẩu': testPassword,
      'Nhập lại mật khẩu': testPassword,
      'Câu trả lời': 'Phở',
    });
    await tap(tester, find.widgetWithText(FilledButton, 'Tạo tài khoản'));
    expect(find.text('Quản lý'), findsOneWidget);

    // Đăng xuất từ tab cuối (tab thứ 4 chỉ chủ tiệm có).
    await tap(tester, find.text('Tài khoản'));
    await tap(tester, find.text('Đăng xuất'));
    expect(find.text('Quên mật khẩu?'), findsOneWidget);

    await tap(tester, find.text('Quên mật khẩu?'));
    await fill(tester, {'Số điện thoại': adminPhone});
    await tap(tester, find.text('Tiếp tục'));
    await fill(tester, {
      'Câu trả lời': 'phở',
      'Mật khẩu mới': 'matkhaumoi',
      'Nhập lại mật khẩu mới': 'matkhaumoi',
    });
    await tap(tester, find.widgetWithText(FilledButton, 'Đổi mật khẩu'));

    await fill(tester, {'Số điện thoại': adminPhone, 'Mật khẩu': 'matkhaumoi'});
    await tap(tester, find.widgetWithText(FilledButton, 'Đăng nhập'));
    expect(find.text('Đặt lịch ngay'), findsOneWidget);
  });

  testWidgets('Khách đăng ký thì không thấy tab Quản lý', (tester) async {
    usePhoneScreen(tester);
    final app = await openApp();
    await signUp(app, adminPhone);
    app.auth.logout();
    await tester.pumpWidget(BarberApp(controller: app));

    await tap(tester, find.text('Chưa có tài khoản? Đăng ký'));
    await fill(tester, {
      'Họ tên': 'Khách',
      'Số điện thoại': customerPhone,
      'Mật khẩu': testPassword,
      'Nhập lại mật khẩu': testPassword,
      'Câu trả lời': 'Phở',
    });
    await tap(tester, find.widgetWithText(FilledButton, 'Tạo tài khoản'));
    expect(find.text('Đặt lịch ngay'), findsOneWidget);
    expect(find.text('Quản lý'), findsNothing);
  });

  testWidgets('Bật vân tay, sửa hồ sơ rồi đăng nhập bằng vân tay',
      (tester) async {
    usePhoneScreen(tester);
    final app = await openApp();
    await signUp(app, adminPhone, name: 'Tên Cũ');
    await tester.pumpWidget(BarberApp(controller: app));
    await tap(tester, find.text('Tài khoản'));
    await tap(tester, find.byType(Switch));
    await tap(tester, find.text('Sửa hồ sơ'));
    await fill(tester, {'Họ tên': 'Tên Mới'});
    await tap(tester, find.text('Lưu'));
    expect(find.text('Tên Mới'), findsOneWidget);

    await tap(tester, find.text('Đăng xuất'));
    await tap(tester, find.text('Đăng nhập bằng vân tay (Tên Mới)'));
    expect(find.text('Đặt lịch ngay'), findsOneWidget);
  });

  testWidgets('Chủ tiệm quản lý dịch vụ, thợ, quyền', (tester) async {
    usePhoneScreen(tester);
    final app = await openApp();
    await signUp(app, adminPhone);
    await signUp(app, customerPhone, name: 'Nhân Viên');
    await app.auth.login(adminPhone, testPassword);
    await tester.pumpWidget(BarberApp(controller: app));
    await tap(tester, find.text('Quản lý'));

    await tap(tester, find.text('Quản lý dịch vụ'));
    await tap(tester, find.text('Thêm dịch vụ'));
    await fill(tester, {
      'Tên dịch vụ': 'Cạo râu',
      'Giá (đồng)': '50000',
      'Thời lượng (phút)': '15',
    });
    await tap(tester, find.text('Lưu'));
    expect(find.text('50.000đ, 15 phút'), findsOneWidget);
    await tap(tester, find.text('Cạo râu'));
    await fill(tester, {'Giá (đồng)': '60000'});
    await tap(tester, find.text('Lưu'));
    expect(find.text('60.000đ, 15 phút'), findsOneWidget);
    await tap(tester, find.byTooltip('Xoá Cạo râu'));
    await tap(tester, find.text('Xoá'));
    expect(find.text('Cạo râu'), findsNothing);
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.text('Quản lý thợ'));
    await tap(tester, find.text('Thêm thợ'));
    await fill(tester, {'Tên thợ': 'Thợ D', 'Sở trường': 'Fade'});
    await tap(tester, find.text('Lưu'));
    expect(find.text('Thợ D'), findsOneWidget);
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.text('Phân quyền tài khoản'));
    await tap(tester, find.text('Nhân Viên'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Thợ'));
    await tap(tester, find.byType(DropdownButtonFormField<String>));
    await tap(tester, find.text('Thợ D').last);
    await tap(tester, find.text('Lưu'));
    expect(find.text('$customerPhone, Thợ (Thợ D)'), findsOneWidget);
    expect(app.auth.accounts.last.role, Role.barber);
  });
}
