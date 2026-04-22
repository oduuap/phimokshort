import 'package:shared_preferences/shared_preferences.dart';

const _kEulaKey = 'eula_accepted';

class EulaService {
  EulaService._();

  static Future<bool> isAccepted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kEulaKey) ?? false;
  }

  static Future<void> markAccepted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEulaKey, true);
  }
}
