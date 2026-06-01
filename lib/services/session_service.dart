import 'package:shared_preferences/shared_preferences.dart';

/// SessionService - mengelola login session pakai SharedPreferences
/// Menyimpan data user yang sedang login agar tidak perlu login ulang
class SessionService {
  // Keys yang disimpan di SharedPreferences
  static const _keyIsLoggedIn = 'isLoggedIn';
  static const _keyUserId     = 'userId';
  static const _keyUserName   = 'userName';
  static const _keyUserRole   = 'userRole';
  static const _keyUserEmail  = 'userEmail';

  // ── Simpan session saat login berhasil ───────────────────────────────────
  Future<void> saveSession({
    required int    userId,
    required String userName,
    required String userRole,
    required String userEmail,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setInt(_keyUserId,      userId);
    await prefs.setString(_keyUserName, userName);
    await prefs.setString(_keyUserRole, userRole);
    await prefs.setString(_keyUserEmail, userEmail);
  }

  // ── Hapus session saat logout ─────────────────────────────────────────────
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ── Getters ───────────────────────────────────────────────────────────────
  Future<bool>    get isLoggedIn async => (await SharedPreferences.getInstance()).getBool(_keyIsLoggedIn) ?? false;
  Future<int?>    get userId     async => (await SharedPreferences.getInstance()).getInt(_keyUserId);
  Future<String?> get userName   async => (await SharedPreferences.getInstance()).getString(_keyUserName);
  Future<String?> get userRole   async => (await SharedPreferences.getInstance()).getString(_keyUserRole);
  Future<String?> get userEmail  async => (await SharedPreferences.getInstance()).getString(_keyUserEmail);
}