import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserId = 'user_id';
  static const String _keyBusinessId = 'business_id';
  static const String _keyLoggedIn = 'logged_in';
  static const String _keyOnboardingCompleted = 'onboarding_completed';

  Future<void> checkFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstRun = prefs.getBool('is_first_run') ?? true;
    if (isFirstRun) {
      await clearAll();
      await setOnboardingCompleted(false);
      await prefs.setBool('is_first_run', false);
    }
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _storage.write(key: _keyOnboardingCompleted, value: completed.toString());
  }

  Future<bool> isOnboardingCompleted() async {
    final value = await _storage.read(key: _keyOnboardingCompleted);
    return value == 'true';
  }

  Future<void> setAccessToken(String token) async {
    await _storage.write(key: _keyAccessToken, value: token);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: _keyAccessToken);
  }

  Future<void> setRefreshToken(String token) async {
    await _storage.write(key: _keyRefreshToken, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _keyRefreshToken);
  }

  Future<void> setUserId(String userId) async {
    await _storage.write(key: _keyUserId, value: userId);
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: _keyUserId);
  }

  Future<void> setBusinessId(String businessId) async {
    await _storage.write(key: _keyBusinessId, value: businessId);
  }

  Future<String?> getBusinessId() async {
    return await _storage.read(key: _keyBusinessId);
  }

  Future<void> setLoggedIn(bool isLoggedIn) async {
    await _storage.write(key: _keyLoggedIn, value: isLoggedIn.toString());
  }

  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: _keyLoggedIn);
    return value == 'true';
  }

  Future<void> clearAll() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyUserId);
    await _storage.delete(key: _keyBusinessId);
    await _storage.delete(key: _keyLoggedIn);
    await _storage.delete(key: _keyOnboardingCompleted);
  }
}
