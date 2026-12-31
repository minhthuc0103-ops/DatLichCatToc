enum Role {
  customer('Khách'),
  barber('Thợ'),
  admin('Chủ tiệm');

  const Role(this.label);
  final String label;
}

/// Tài khoản đăng nhập. Mật khẩu và câu trả lời bảo mật chỉ lưu dạng băm.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.passwordHash,
    required this.securityQuestion,
    required this.answerHash,
    this.barberId,
  });

  final String id;
  final String name;

  /// Dùng để đăng nhập, không trùng nhau.
  final String phone;
  final String email;
  final Role role;

  /// Hồ sơ thợ gắn với tài khoản, chỉ có khi [role] là thợ.
  final String? barberId;

  final String passwordHash;
  final String securityQuestion;
  final String answerHash;

  Account copyWith({
    String? name,
    String? phone,
    String? email,
    String? passwordHash,
  }) =>
      Account(
        id: id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        role: role,
        barberId: barberId,
        passwordHash: passwordHash ?? this.passwordHash,
        securityQuestion: securityQuestion,
        answerHash: answerHash,
      );

  /// Đổi quyền; [barberId] chỉ truyền khi chuyển thành thợ.
  Account withRole(Role role, {String? barberId}) => Account(
        id: id,
        name: name,
        phone: phone,
        email: email,
        role: role,
        barberId: barberId,
        passwordHash: passwordHash,
        securityQuestion: securityQuestion,
        answerHash: answerHash,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'role': role.name,
        'barberId': barberId,
        'passwordHash': passwordHash,
        'securityQuestion': securityQuestion,
        'answerHash': answerHash,
      };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        role: Role.values.byName(json['role'] as String),
        barberId: json['barberId'] as String?,
        passwordHash: json['passwordHash'] as String,
        securityQuestion: json['securityQuestion'] as String,
        answerHash: json['answerHash'] as String,
      );
}
