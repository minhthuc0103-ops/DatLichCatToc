/// Một dịch vụ của tiệm (cắt, gội, uốn...).
class Service {
  const Service({
    required this.id,
    required this.name,
    required this.price,
    required this.minutes,
    this.description = '',
  });

  final String id;
  final String name;

  /// Giá tính bằng đồng.
  final int price;

  /// Thời lượng dự kiến, dùng để tính giờ kết thúc và tránh trùng lịch.
  final int minutes;

  /// Mô tả cho khách xem, có thể để trống.
  final String description;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'minutes': minutes,
        'description': description,
      };

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json['id'] as String,
        name: json['name'] as String,
        price: json['price'] as int,
        minutes: json['minutes'] as int,
        // Bản lưu cũ chưa có mô tả.
        description: json['description'] as String? ?? '',
      );
}
