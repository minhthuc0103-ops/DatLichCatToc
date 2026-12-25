/// Một dịch vụ của tiệm (cắt, gội, uốn...).
class Service {
  const Service({
    required this.id,
    required this.name,
    required this.price,
    required this.minutes,
  });

  final String id;
  final String name;

  /// Giá tính bằng đồng.
  final int price;

  /// Thời lượng dự kiến, dùng để tính giờ kết thúc và tránh trùng lịch.
  final int minutes;
}
