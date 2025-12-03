import 'package:hive_flutter/hive_flutter.dart';
import '../utils/auth_utils.dart';

class AuthService {
  Box get _users => Hive.box('users');

  bool emailExists(String email) => _users.containsKey(email);

  Future<String?> register({
    required String username,
    required String email,
    required String password,
  }) async {
    if (emailExists(email)) {
      return 'Email sudah terdaftar!';
    }

    final salt = generateSalt();
    final passwordHash = hashPassword(password, salt);

    await _users.put(email, {
      'username': username,
      'email': email,
      'passwordHash': passwordHash,
      'salt': salt,
    });

    return null;
  }

  String? login({required String email, required String password}) {
    if (!_users.containsKey(email)) return null;

    final data = _users.get(email) as Map;
    final salt = data['salt'] as String;
    final storedHash = data['passwordHash'] as String;
    final username = data['username'] as String;

    final inputHash = hashPassword(password, salt);

    if (inputHash == storedHash) {
      return username;
    }
    return null;
  }

  Map<String, dynamic>? getUserData(String email) {
    if (!_users.containsKey(email)) return null;
    return Map<String, dynamic>.from(_users.get(email));
  }

  Future<void> updateUserData(String email, Map<String, dynamic> data) async {
    await _users.put(email, data);
  }
}
