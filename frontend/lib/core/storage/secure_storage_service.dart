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
  static const String _keyPendingBusiness = 'pending_business';

  Future<void> checkFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstRun = prefs.getBool('is_first_run') ?? true;
    if (isFirstRun) {
      await clearAll();
      await _storage.delete(key: _keyOnboardingCompleted);
      await prefs.remove(_keyOnboardingCompleted);
      await prefs.setBool('is_first_run', false);
    }
  }

  Future<void> setPendingBusinessJson(String? jsonStr) async {
    if (jsonStr == null) {
      await _storage.delete(key: _keyPendingBusiness);
    } else {
      await _storage.write(key: _keyPendingBusiness, value: jsonStr);
    }
  }

  Future<String?> getPendingBusinessJson() async {
    return await _storage.read(key: _keyPendingBusiness);
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _storage.write(key: _keyOnboardingCompleted, value: completed.toString());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingCompleted, completed);
  }

  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    final prefsValue = prefs.getBool(_keyOnboardingCompleted);
    if (prefsValue == true) {
      return true;
    }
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

  static const String _keyLikedPosts = 'liked_post_ids';

  Future<List<String>> getLikedPostIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyLikedPosts) ?? const [];
  }

  Future<void> toggleLikedPostId(String postId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyLikedPosts) ?? <String>[];
    if (list.contains(postId)) {
      list.remove(postId);
    } else {
      list.add(postId);
    }
    await prefs.setStringList(_keyLikedPosts, list);
  }

  Future<void> clearAll() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyUserId);
    await _storage.delete(key: _keyBusinessId);
    await _storage.delete(key: _keyLoggedIn);
    await _storage.delete(key: _keyPendingBusiness);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLikedPosts);
  }
}
