import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefs {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Save user details including `user_id`
  static Future<void> saveUserDetails(
      String fullName, String email, int user_id) async {
    await _prefs?.setString('full_name', fullName);
    await _prefs?.setString('email', email);
    await _prefs?.setInt('user_id', user_id);

    // 🔹 Debugging logs
    print("Saved user_id: $user_id");
    print("Saved Full Name: $fullName");
    print("Saved Email: $email");
  }

  /// Fetch stored user ID
  static Future<int> getUserIdAsync() async {
    if (_prefs == null) await init(); // Ensure initialization
    int? userId = _prefs?.getInt('user_id') ?? 100; // Fetch user_id
    print("🔍 Retrieved user_id: $userId"); // Debugging log
    return userId ?? -1; // Return default if null
  }

  /// Fetch stored full name
  static Future<String> getFullNameAsync() async {
    return _prefs?.getString('full_name') ?? "User_s";
  }

  /// Fetch stored email
  static Future<String> getEmailAsync() async {
    return _prefs?.getString('email') ?? "No Email";
  }

  /// Clear stored user data
  static Future<void> clearUserData() async {
    await _prefs?.clear();
  }
}
