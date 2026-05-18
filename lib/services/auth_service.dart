import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'firebase_service.dart';

class AuthService {
  static UserModel? currentUser;

  static Future<UserModel> login(String email, String password) async {
    final res = await ApiService.post('/auth/login', {'email': email, 'password': password}, auth: false);
    final user = UserModel.fromJson(res['data']);
    currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', user.token);
    await prefs.setString('role', user.role);
    await prefs.setString('userId', user.userId);
    await prefs.setString('name', user.name);
    try { await FirebaseService.registerTokenOnBackend(); } catch (_) {}
    return user;
  }

  static Future<void> logout() async {
    currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return null;
    currentUser = UserModel(
      token: token,
      role: prefs.getString('role') ?? 'CLIENT',
      userId: prefs.getString('userId') ?? '',
      name: prefs.getString('name') ?? '',
    );
    return currentUser;
  }
}
