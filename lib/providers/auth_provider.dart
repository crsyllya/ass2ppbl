import 'package:flutter/foundation.dart';
import '../models/model.dart';
import '../services/database_helpers.dart';
import '../services/session_service.dart';

class AuthProvider extends ChangeNotifier {
  final _db      = DatabaseHelper.instance;
  final _session = SessionService();

  UserModel? currentUser;
  bool isLoading   = false;
  String? errorMsg;

  bool get isLoggedIn => currentUser != null;
  String get role     => currentUser?.role ?? '';

  // Auto-login: cek SharedPreferences saat app dibuka
  Future<void> tryAutoLogin() async {
    final loggedIn = await _session.isLoggedIn;
    if (!loggedIn) return;

    final id = await _session.userId;
    if (id == null) return;

    currentUser = await _db.getUserById(id);
    notifyListeners();
  }

  // Login
  Future<bool> login(String email, String password) async {
    isLoading = true; errorMsg = null;
    notifyListeners();

    final user = await _db.login(email, password);
    isLoading  = false;

    if (user == null) {
      errorMsg = 'Email atau password salah.';
      notifyListeners();
      return false;
    }

    currentUser = user;
    await _session.saveSession(
      userId:    user.id!,
      userName:  user.name,
      userRole:  user.role,
      userEmail: user.email,
    );
    notifyListeners();
    return true;
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String role = 'visitor',
  }) async {
    isLoading = true; errorMsg = null;
    notifyListeners();

    final exists = await _db.emailExists(email.trim());
    if (exists) {
      errorMsg = 'Email sudah terdaftar.';
      isLoading = false;
      notifyListeners();
      return false;
    }

    final user = UserModel(
      name: name.trim(), email: email.trim(),
      password: password, role: role,
    );
    final id = await _db.insertUser(user);
    currentUser = user.copyWith(id: id);

    await _session.saveSession(
      userId: id, userName: name.trim(),
      userRole: role, userEmail: email.trim(),
    );

    isLoading = false;
    notifyListeners();
    return true;
  }

  // Logout
  Future<void> logout() async {
    await _session.clearSession();
    currentUser = null;
    notifyListeners();
  }
}

extension on UserModel {
  UserModel copyWith({int? id}) => UserModel(
    id: id ?? this.id, name: name, email: email,
    password: password, role: role,
  );
}