import 'package:hive_flutter/hive_flutter.dart';

class SessionService {
  Box get _session => Hive.box('session');

  Future<void> saveSession({
    required String email,
    required String username,
    required bool rememberMe,
  }) async {
    await _session.put('email', email);
    await _session.put('username', username);
    await _session.put('rememberMe', rememberMe);
  }

  String? getEmail() => _session.get('email') as String?;
  String? getUsername() => _session.get('username') as String?;
  bool getRememberMe() =>
      _session.get('rememberMe', defaultValue: false) as bool;

  Future<void> clear() async => _session.clear();
}
