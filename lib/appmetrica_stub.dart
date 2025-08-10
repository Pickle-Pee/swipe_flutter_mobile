/// lib/appmetrica_stub.dart
/// Заменитель appmetrica_plugin для тех случаев, когда мы компилируемся в Web.

class AppMetricaConfig {
  final String apiKey;
  AppMetricaConfig(this.apiKey);
}

class AppMetrica {
  static Future<void> activate(AppMetricaConfig config) async {
    // «Заглушка» — в Web ничего не делаем.
  }

  static Future<void> reportEvent(String name,
      {Map<String, Object>? attributes}) async {
    // Заглушка
  }

  static Future<void> reportError(String message,
      {String? error, Map<String, Object>? attributes}) async {
    // Заглушка
  }

  // Если у вас ещё есть какие-то методы из appmetrica_plugin,
  // добавьте их сюда (но можно пока оставить пустыми).
}
