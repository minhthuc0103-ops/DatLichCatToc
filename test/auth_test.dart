import 'package:dat_lich_cat_toc/app_controller.dart';
import 'package:dat_lich_cat_toc/auth_controller.dart';
import 'package:dat_lich_cat_toc/data/sample_data.dart';
import 'package:dat_lich_cat_toc/models/account.dart';
import 'package:dat_lich_cat_toc/models/barber.dart';
import 'package:dat_lich_cat_toc/models/service.dart';
import 'package:dat_lich_cat_toc/services/biometric_service.dart';
import 'package:dat_lich_cat_toc/services/password_hasher.dart';
import 'package:dat_lich_cat_toc/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Account accountOf(AppController app, String phone) =>
    app.auth.accounts.firstWhere((a) => a.phone == phone);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Người đầu tiên là chủ tiệm, người sau là khách', () async {
    final app = await openApp();
    expect(app.auth.needsSetup, isTrue);
    expect(await signUp(app, adminPhone), isNull);
    expect(app.auth.isAdmin, isTrue);
    expect(await signUp(app, customerPhone), isNull);
    expect(app.auth.currentUser!.role, Role.customer);
    expect(await signUp(app, '+84 900 000 002'), isNotNull,
        reason: 'trùng số dù viết khác');
  });

  test('Tài khoản còn sau khi mở lại app, phải đăng nhập lại', () async {
    await signUp(await openApp(), adminPhone);
    final app = await openApp();
    expect(app.auth.currentUser, isNull);
    expect(await app.auth.login(adminPhone, 'sai'), isNotNull);
    expect(app.auth.currentUser, isNull);
    expect(await app.auth.login('090 000 0001', testPassword), isNull);
    expect(app.auth.currentUser!.phone, adminPhone);
  });

  test('Sai 5 lần thì khoá 30 giây', () async {
    final clock = FakeClock();
    final app = await openApp(clock: clock);
    await signUp(app, adminPhone);
    app.auth.logout();
    for (var i = 0; i < AuthController.maxAttempts; i++) {
      await app.auth.login(adminPhone, 'sai');
    }
    expect(await app.auth.login(adminPhone, testPassword), contains('30 giây'));
    clock.time = clock.time.add(AuthController.lockDuration);
    expect(await app.auth.login(adminPhone, testPassword), isNull);
  });

  test('Quên mật khẩu', () async {
    final app = await openApp();
    await signUp(app, adminPhone);
    expect(await app.auth.setBiometric(true), isNull);
    app.auth.logout();
    Future<String?> reset(String answer) => app.auth.resetPassword(
        phone: adminPhone, answer: answer, newPassword: 'matkhaumoi');

    expect(app.auth.securityQuestionOf(adminPhone), 'Món ăn?');
    expect(await reset('bún'), isNotNull);
    expect(await reset(' phở '), isNull);
    expect(app.auth.biometricAccount, isNull, reason: 'phải bật lại');
    expect(await app.auth.login(adminPhone, testPassword), isNotNull);
    expect(await app.auth.login(adminPhone, 'matkhaumoi'), isNull);
  });

  test('Đăng nhập bằng vân tay', () async {
    final bio = FakeBiometrics()..error = 'Máy chưa đăng ký vân tay';
    var app = await openApp(biometrics: bio);
    await signUp(app, adminPhone);
    expect(await app.auth.setBiometric(true), isNotNull);
    expect(app.auth.biometricAccount, isNull);
    bio.error = null;
    expect(await app.auth.setBiometric(true), isNull);

    app = await openApp(biometrics: bio);
    bio.error = 'Đã huỷ quét';
    expect(await app.auth.loginWithBiometric(), 'Đã huỷ quét');
    expect(app.auth.currentUser, isNull);
    bio.error = null;
    expect(await app.auth.loginWithBiometric(), isNull);
    expect(app.auth.currentUser!.phone, adminPhone);

    await app.auth.setBiometric(false);
    expect(await app.auth.loginWithBiometric(), isNotNull);

    // Máy thêm vân tay mới: khoá cũ mất, phải bật lại.
    await app.auth.setBiometric(true);
    app.auth.logout();
    bio.error = BiometricService.keyLost;
    expect(await app.auth.loginWithBiometric(), BiometricService.keyLost);
    expect(app.auth.currentUser, isNull);
    expect(app.auth.biometricAccount, isNull);
  });

  test('Phân quyền', () async {
    final app = await openApp();
    await signUp(app, adminPhone);
    await signUp(app, customerPhone);
    await signUp(app, '0900000003');
    final admin = accountOf(app, adminPhone);

    // Khách không được dùng chức năng của chủ tiệm.
    expect(() => app.auth.setRole(admin, Role.customer), throwsStateError);
    expect(() => app.deleteService(sampleServices[0]), throwsStateError);
    expect(() => app.saveBarber(sampleBarbers[0]), throwsStateError);
    expect(app.services.length, sampleServices.length);

    await app.auth.login(adminPhone, testPassword);
    expect(await app.auth.setRole(admin, Role.customer), isNotNull);
    final a = accountOf(app, customerPhone);
    final b = accountOf(app, '0900000003');
    expect(await app.auth.setRole(a, Role.barber), isNotNull);
    expect(await app.auth.setRole(a, Role.barber, barberId: 'tho-1'), isNull);
    expect(await app.auth.setRole(b, Role.barber, barberId: 'tho-1'), isNotNull,
        reason: 'mỗi thợ một tài khoản');

    // Thợ đang gắn tài khoản thì chưa xoá được.
    expect(await app.deleteBarber(sampleBarbers[0]), isNotNull);
    expect(
        await app.auth.setRole(accountOf(app, customerPhone), Role.customer),
        isNull);
    expect(accountOf(app, customerPhone).barberId, isNull);
    expect(await app.deleteBarber(sampleBarbers[0]), isNull);
  });

  test('Sửa hồ sơ', () async {
    final app = await openApp();
    await signUp(app, adminPhone);
    await signUp(app, customerPhone);
    Future<String?> update(String phone) => app.auth
        .updateProfile(name: ' Tên Mới ', phone: phone, email: 'a@b.vn');

    expect(await update(adminPhone), isNotNull, reason: 'trùng số');
    expect(await update('0911111111'), isNull);
    expect(app.auth.currentUser!.name, 'Tên Mới');
    expect(app.auth.currentUser!.role, Role.customer);
    expect(await app.auth.login('0911111111', testPassword), isNull);
  });

  test('Thêm, sửa, xoá dịch vụ và thợ, còn sau khi mở lại app', () async {
    var app = await openApp();
    await signUp(app, adminPhone);
    await app.saveService(
        const Service(id: 'moi', name: 'Cạo râu', price: 50000, minutes: 15));
    await app.saveService(
        const Service(id: 'cat', name: 'Cắt', price: 90000, minutes: 30));
    for (final s in sampleServices.skip(1)) {
      await app.deleteService(s);
    }
    await app.saveBarber(const Barber(id: 'x', name: 'Thợ D', specialty: 'Fade'));
    for (final b in [...app.barbers]) {
      expect(await app.deleteBarber(b), isNull);
    }

    app = await openApp();
    expect([for (final s in app.services) '${s.name} ${s.price}'],
        ['Cắt 90000', 'Cạo râu 50000']);
    expect(app.barbers, isEmpty, reason: 'xoá hết không hiện lại dữ liệu mẫu');
  });

  test('Khách chỉ thấy và huỷ được lịch của mình', () async {
    final app = await openApp();
    await signUp(app, adminPhone);
    final start = DateTime(2026, 1, 6, 9);
    expect(
        await app.book(sampleServices[0], sampleBarbers[0], start), isTrue);
    final booking = app.bookings.single;
    expect(await app.deleteBarber(sampleBarbers[0]), isNotNull,
        reason: 'còn lịch hẹn');

    await signUp(app, customerPhone);
    expect(app.bookings, isEmpty);
    expect(app.nextBooking, isNull);
    expect(app.allBookings.length, 1);
    expect(await app.book(sampleServices[0], sampleBarbers[0], start), isFalse);
    expect(() => app.cancel(booking), throwsStateError);
  });

  test('Băm mật khẩu thật', () async {
    const hasher = PasswordHasher();
    final a = await hasher.hash('matkhau');
    expect(a, isNot(contains('matkhau')));
    expect(a, isNot(await hasher.hash('matkhau')), reason: 'salt khác nhau');
    expect(await hasher.verify('matkhau', a), isTrue);
    expect(await hasher.verify('matkhau1', a), isFalse);
  });

  test('Kiểm tra ô nhập', () {
    expect(normalizePhone('+84 912 345 678'), '0912345678');
    expect(validatePhone('0912345678'), isNull);
    expect(validatePhone('091234567'), isNotNull);
    expect(validateEmail(''), isNull);
    expect(validateEmail('abc'), isNotNull);
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword('      '), isNotNull);
    expect(validatePositiveInt('0', max: 10), isNotNull);
    expect(validatePositiveInt('11', max: 10), isNotNull);
    expect(validatePositiveInt('10', max: 10), isNull);
  });
}
