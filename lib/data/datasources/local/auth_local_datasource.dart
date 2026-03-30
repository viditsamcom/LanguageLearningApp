import 'package:hive/hive.dart';

class AuthLocalDatasource {
  static const String _boxName = 'auth';
  static const String _emailKey = 'email';
  static const String _passwordKey = 'password';
  static const String _isLoggedInKey = 'isLoggedIn';

  late Box _authBox;

  Future<void> init() async {
    _authBox = await Hive.openBox(_boxName);
  }

  bool get isLoggedIn => _authBox.get(_isLoggedInKey, defaultValue: false) as bool;

  String? get savedEmail => _authBox.get(_emailKey) as String?;

  Future<void> saveUser(String email, String password) async {
    await _authBox.put(_emailKey, email);
    await _authBox.put(_passwordKey, password);
    await _authBox.put(_isLoggedInKey, true);
  }

  Future<bool> validateLogin(String email, String password) async {
    final storedEmail = _authBox.get(_emailKey) as String?;
    final storedPassword = _authBox.get(_passwordKey) as String?;
    if (storedEmail == email && storedPassword == password) {
      await _authBox.put(_isLoggedInKey, true);
      return true;
    }
    return false;
  }

  bool get hasAccount => _authBox.get(_emailKey) != null;

  Future<void> logout() async {
    await _authBox.put(_isLoggedInKey, false);
  }

  Future<void> clearAll() async {
    await _authBox.clear();
  }
}
