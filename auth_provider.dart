import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class AppUser {
  final int id;
  final String name;
  final String? email;
  final String? avatar;
  final String tier; // free | silver | platinum | star

  AppUser({required this.id, required this.name, this.email, this.avatar, required this.tier});

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as int,
        name: j['name'] ?? 'Student',
        email: j['email'],
        avatar: j['avatar'],
        tier: j['tier'] ?? 'free',
      );
}

class AuthProvider extends ChangeNotifier {
  final ApiClient api;
  AppUser? user;
  bool restoring = true;

  AuthProvider(this.api) {
    _restore();
  }

  bool get isLoggedIn => user != null;

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('token');
    if (saved != null) {
      api.token = saved;
      try {
        final me = await api.get('me');
        user = AppUser.fromJson(me);
      } catch (_) {
        api.token = null;
        await prefs.remove('token');
      }
    }
    restoring = false;
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    final data = await api.post('login', {'username': username, 'password': password});
    api.token = data['token'] as String;
    user = AppUser.fromJson(data['user']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', api.token!);
    notifyListeners();
  }

  Future<void> logout() async {
    api.token = null;
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }
}
