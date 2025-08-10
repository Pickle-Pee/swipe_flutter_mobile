import 'package:shared_preferences/shared_preferences.dart';

class PromoUtils {
  static const _promoShownKey = 'promo_shown';

  /// Проверяем, показывали ли уже промо
  static Future<bool> hasShownPromo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_promoShownKey) ?? false;
  }

  /// Устанавливаем флаг «промо уже показывали»
  static Future<void> setShownPromo(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_promoShownKey, value);
  }
}
