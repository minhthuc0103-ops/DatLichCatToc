/// Thợ cắt tóc.
class Barber {
  const Barber({required this.id, required this.name, required this.specialty});

  final String id;
  final String name;
  final String specialty;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'specialty': specialty};

  factory Barber.fromJson(Map<String, dynamic> json) => Barber(
        id: json['id'] as String,
        name: json['name'] as String,
        specialty: json['specialty'] as String,
      );
}
