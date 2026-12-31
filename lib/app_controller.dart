import 'package:flutter/widgets.dart';

import 'auth_controller.dart';
import 'data/booking_repository.dart';
import 'data/catalog_repository.dart';
import 'data/review_repository.dart';
import 'models/account.dart';
import 'models/barber.dart';
import 'models/booking.dart';
import 'models/review.dart';
import 'models/service.dart';
import 'services/reminder_service.dart';
import 'utils/new_id.dart';

/// Một khung giờ trên màn đặt lịch.
typedef TimeSlot = ({DateTime start, bool available});

/// Dịch vụ, thợ, lịch hẹn, đánh giá và các quy tắc đi kèm.
class AppController extends ChangeNotifier {
  /// [now] cho phép test cố định thời gian.
  AppController({
    required this.repository,
    required this.catalog,
    required this.reviewRepository,
    required this.auth,
    this.reminders,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now {
    // Đổi người đăng nhập thì danh sách lịch hẹn cũng đổi theo.
    auth.addListener(notifyListeners);
  }

  final BookingRepository repository;
  final CatalogRepository catalog;
  final ReviewRepository reviewRepository;
  final AuthController auth;
  final DateTime Function() now;

  /// Null khi không cần nhắc lịch (ví dụ trong test).
  final ReminderService? reminders;

  static const openHour = 9;
  static const closeHour = 20;
  static const slotMinutes = 30;

  List<Service> _services = [];
  List<Barber> _barbers = [];
  List<Booking> _bookings = [];
  List<Review> _reviews = [];

  /// Mọi thay đổi (đặt, đổi, huỷ, thợ từ chối, đăng xuất) đều đi qua đây nên
  /// lịch nhắc trên máy luôn khớp với lịch của người đang đăng nhập.
  @override
  void notifyListeners() {
    super.notifyListeners();
    reminders?.sync([
      for (final b in bookings)
        if (b.isActive && b.start.isAfter(now())) b,
    ]);
  }

  List<Service> get services => List.unmodifiable(_services);
  List<Barber> get barbers => List.unmodifiable(_barbers);

  /// Lịch của mọi khách (cho màn hình của thợ), sắp theo giờ bắt đầu.
  List<Booking> get allBookings => List.unmodifiable(_bookings);

  /// Lịch của người đang đăng nhập, sắp theo giờ bắt đầu.
  List<Booking> get bookings => List.unmodifiable(
        _bookings.where((b) => b.customerId == auth.currentUser?.id),
      );

  /// Lịch gần nhất sắp tới, null nếu không có.
  Booking? get nextBooking {
    for (final b in bookings) {
      if (b.isActive && b.start.isAfter(now())) return b;
    }
    return null;
  }

  Future<void> load() async {
    _services = await catalog.fetchServices();
    _barbers = await catalog.fetchBarbers();
    _reviews = await reviewRepository.fetchAll();
    await _loadBookings();
  }

  Future<void> _loadBookings() async {
    _bookings = await repository.fetchAll()
      ..sort((a, b) => a.start.compareTo(b.start));
    notifyListeners();
  }

  /// Các khung giờ trong [day], kèm việc còn đặt được hay không.
  /// [ignoreId]: lịch đang được đổi, không tính là chiếm chỗ.
  List<TimeSlot> slotsFor(Service service, Barber barber, DateTime day,
          {String? ignoreId}) =>
      [
        for (var m = openHour * 60; m < closeHour * 60; m += slotMinutes)
          _slot(service, barber, DateTime(day.year, day.month, day.day, 0, m),
              ignoreId),
      ];

  TimeSlot _slot(
          Service service, Barber barber, DateTime start, String? ignoreId) =>
      (
        start: start,
        available: isAvailable(service, barber, start, ignoreId: ignoreId),
      );

  /// Đặt được khi: chưa qua giờ, nằm trong giờ mở cửa, thợ không bận.
  bool isAvailable(Service service, Barber barber, DateTime start,
      {String? ignoreId}) {
    final end = start.add(Duration(minutes: service.minutes));
    final open = DateTime(start.year, start.month, start.day, openHour);
    final close = DateTime(start.year, start.month, start.day, closeHour);
    return start.isAfter(now()) &&
        !start.isBefore(open) &&
        !end.isAfter(close) &&
        !_bookings.any((b) =>
            b.id != ignoreId &&
            b.barber.id == barber.id &&
            b.overlaps(start, end));
  }

  /// Trả về false nếu khung giờ không còn đặt được.
  Future<bool> book(Service service, Barber barber, DateTime start) async {
    final user = auth.currentUser;
    // Lấy lại bản mới nhất, phòng khi chủ tiệm vừa sửa hoặc xoá.
    final s = _services.where((x) => x.id == service.id).firstOrNull;
    final b = _barbers.where((x) => x.id == barber.id).firstOrNull;
    if (user == null || s == null || b == null) return false;
    if (!isAvailable(s, b, start)) return false;
    await repository.add(Booking(
      id: newId(),
      customerId: user.id,
      service: s,
      barber: b,
      start: start,
    ));
    await _loadBookings();
    return true;
  }

  bool canReschedule(Booking b) => canCancel(b);

  /// Đổi dịch vụ, thợ hoặc giờ; lịch quay về chờ xác nhận.
  /// Trả về false nếu không đổi được nữa hoặc giờ mới đã kín.
  Future<bool> reschedule(
      Booking booking, Service service, Barber barber, DateTime start) async {
    if (booking.customerId != auth.currentUser?.id) {
      throw StateError('Chỉ đổi được lịch của mình');
    }
    // Đọc lại từ nơi lưu: thợ có thể vừa đổi trạng thái.
    await _loadBookings();
    final latest = _latest(booking);
    final s = _services.where((x) => x.id == service.id).firstOrNull;
    final b = _barbers.where((x) => x.id == barber.id).firstOrNull;
    if (s == null || b == null || !canReschedule(latest)) return false;
    if (!isAvailable(s, b, start, ignoreId: latest.id)) return false;
    await repository.update(latest.copyWith(
      service: s,
      barber: b,
      start: start,
      status: BookingStatus.pending,
    ));
    await _loadBookings();
    return true;
  }

  Future<void> cancel(Booking booking) async {
    if (booking.customerId != auth.currentUser?.id) {
      throw StateError('Chỉ huỷ được lịch của mình');
    }
    // Bản mới nhất: thợ có thể vừa đổi trạng thái khi hộp thoại đang mở.
    final latest = _latest(booking);
    if (!canCancel(latest)) throw StateError('Lịch này không huỷ được nữa');
    await _setStatus(latest, BookingStatus.cancelled);
  }

  bool canCancel(Booking b) => b.isActive && b.start.isAfter(now());

  Booking _latest(Booking booking) =>
      _bookings.firstWhere((b) => b.id == booking.id);

  Future<void> _setStatus(Booking booking, BookingStatus status) async {
    await repository.update(booking.copyWith(status: status));
    await _loadBookings();
  }

  // Xử lý lịch: thợ của lịch đó, hoặc chủ tiệm (thợ có thể chưa có tài khoản).
  // Trả về câu lỗi, null là thành công.

  bool canConfirm(Booking b) =>
      b.status == BookingStatus.pending && !b.isExpired(now());

  /// Hoàn thành được từ lúc tới giờ hẹn.
  bool canComplete(Booking b) =>
      b.status == BookingStatus.confirmed && !b.start.isAfter(now());

  Future<String?> confirmBooking(Booking booking) =>
      _handle(booking, canConfirm, BookingStatus.confirmed);

  Future<String?> rejectBooking(Booking booking) =>
      _handle(booking, canConfirm, BookingStatus.rejected);

  Future<String?> completeBooking(Booking booking) =>
      _handle(booking, canComplete, BookingStatus.completed);

  Future<String?> _handle(Booking booking, bool Function(Booking) allowed,
      BookingStatus status) async {
    if (!auth.isAdmin && auth.currentUser?.barberId != booking.barber.id) {
      throw StateError('Chỉ xử lý được lịch của mình');
    }
    final latest = _latest(booking);
    if (!allowed(latest)) return 'Lịch này vừa thay đổi, không làm được nữa';
    await _setStatus(latest, status);
    return null;
  }

  /// Khách của lịch hẹn hoặc của đánh giá.
  Account? customerOf(String customerId) =>
      auth.accounts.where((a) => a.id == customerId).firstOrNull;

  // Đánh giá, mới nhất trước.

  List<Review> reviewsOfService(String id) =>
      _reviewsWhere((r) => r.serviceId == id);

  List<Review> reviewsOfBarber(String id) =>
      _reviewsWhere((r) => r.barberId == id);

  List<Review> _reviewsWhere(bool Function(Review) test) =>
      _reviews.where(test).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Rating ratingOfService(String id) =>
      Rating.of(_reviews.where((r) => r.serviceId == id));

  Rating ratingOfBarber(String id) =>
      Rating.of(_reviews.where((r) => r.barberId == id));

  /// Chỉ khách của lịch đã hoàn thành, mỗi lịch một lần. Thợ không được tự
  /// đánh giá mình.
  bool canReview(Booking b) {
    final user = auth.currentUser;
    return user != null &&
        b.customerId == user.id &&
        b.barber.id != user.barberId &&
        b.status == BookingStatus.completed &&
        !_reviews.any((r) => r.bookingId == b.id);
  }

  Future<String?> addReview(Booking booking, int stars, String comment) async {
    if (stars < 1 || stars > 5) return 'Hãy chọn số sao';
    final latest = _latest(booking);
    if (!canReview(latest)) return 'Không đánh giá được lịch này';
    final review = Review(
      bookingId: latest.id,
      customerId: latest.customerId,
      serviceId: latest.service.id,
      barberId: latest.barber.id,
      stars: stars,
      comment: comment.trim(),
      createdAt: now(),
    );
    await reviewRepository.add(review);
    _reviews = [..._reviews, review];
    notifyListeners();
    return null;
  }

  // Quản lý dịch vụ và thợ: chỉ chủ tiệm. Lịch đã đặt giữ giá và thời lượng
  // lúc đặt nên sửa/xoá dịch vụ không ảnh hưởng lịch cũ.

  Future<void> saveService(Service service) async {
    auth.requireAdmin();
    await _setServices(_upsert(_services, service, (s) => s.id));
  }

  Future<void> deleteService(Service service) async {
    auth.requireAdmin();
    await _setServices(_services.where((s) => s.id != service.id).toList());
  }

  Future<void> saveBarber(Barber barber) async {
    auth.requireAdmin();
    await _setBarbers(_upsert(_barbers, barber, (b) => b.id));
  }

  /// Trả về câu lỗi nếu chưa xoá được thợ, null nếu đã xoá.
  Future<String?> deleteBarber(Barber barber) async {
    auth.requireAdmin();
    if (_bookings.any((b) =>
        b.barber.id == barber.id && b.isActive && b.end.isAfter(now()))) {
      return 'Thợ còn lịch hẹn sắp tới nên chưa xoá được';
    }
    if (auth.accounts.any((a) => a.barberId == barber.id)) {
      return 'Có tài khoản đang gắn với thợ này, hãy đổi quyền tài khoản trước';
    }
    await _setBarbers(_barbers.where((b) => b.id != barber.id).toList());
    return null;
  }

  Future<void> _setServices(List<Service> list) async {
    await catalog.saveServices(list);
    _services = list;
    notifyListeners();
  }

  Future<void> _setBarbers(List<Barber> list) async {
    await catalog.saveBarbers(list);
    _barbers = list;
    notifyListeners();
  }

  /// Thay phần tử cùng id, chưa có thì thêm vào cuối.
  static List<T> _upsert<T>(List<T> list, T item, String Function(T) id) {
    final i = list.indexWhere((x) => id(x) == id(item));
    return i < 0 ? [...list, item] : ([...list]..[i] = item);
  }

  @override
  void dispose() {
    auth.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Đưa [AppController] xuống cây widget: `AppScope.of(context)`.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
