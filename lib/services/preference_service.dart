import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class PreferenceService {
  static final PreferenceService _instance = PreferenceService._internal();
  factory PreferenceService() => _instance;
  PreferenceService._internal();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> setUserId(String userId) async {
    final p = await prefs;
    await p.setString(AppConstants.prefUserId, userId);
  }

  Future<String?> getUserId() async {
    final p = await prefs;
    return p.getString(AppConstants.prefUserId);
  }

  Future<void> setUserEmail(String email) async {
    final p = await prefs;
    await p.setString(AppConstants.prefUserEmail, email);
  }

  Future<String?> getUserEmail() async {
    final p = await prefs;
    return p.getString(AppConstants.prefUserEmail);
  }

  Future<void> setLoggedIn(bool isLoggedIn) async {
    final p = await prefs;
    await p.setBool(AppConstants.prefIsLoggedIn, isLoggedIn);
  }

  Future<bool> isLoggedIn() async {
    final p = await prefs;
    return p.getBool(AppConstants.prefIsLoggedIn) ?? false;
  }

  Future<void> clearAll() async {
    final p = await prefs;
    await p.clear();
  }
}
