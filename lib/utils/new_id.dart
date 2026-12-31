import 'dart:math';

final _random = Random.secure();

/// Id duy nhất: thời gian + phần ngẫu nhiên.
String newId() => '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '${_random.nextInt(1 << 32).toRadixString(36)}';
