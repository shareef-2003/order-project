import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  static const String _tokenKey = 'token';
  String? _token; // متغير لتخزين التوكن

  // دالة لجلب التوكن من SharedPreferences
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey); // جلب التوكن من SharedPreferences
  }

  // دالة للحصول على التوكن
  String? get token => _token; // استرجاع التوكن

  // دالة لحذف التوكن
  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey); // حذف التوكن من SharedPreferences
    _token = null; // إعادة تعيين المتغير
  }
}