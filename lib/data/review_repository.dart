import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/review.dart';

/// Nơi lưu đánh giá của khách.
abstract class ReviewRepository {
  Future<List<Review>> fetchAll();
  Future<void> add(Review review);
}

/// Lưu trên máy bằng shared_preferences (chuỗi JSON).
class LocalReviewRepository implements ReviewRepository {
  LocalReviewRepository(this._prefs);

  static const _key = 'reviews';

  final SharedPreferences _prefs;

  @override
  Future<List<Review>> fetchAll() async => [
        for (final item in jsonDecode(_prefs.getString(_key) ?? '[]') as List)
          Review.fromJson(item as Map<String, dynamic>),
      ];

  @override
  Future<void> add(Review review) async {
    final all = [...await fetchAll(), review];
    await _prefs.setString(_key, jsonEncode([for (final r in all) r.toJson()]));
  }
}
