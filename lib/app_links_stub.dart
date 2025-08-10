/// lib/app_links_stub.dart
/// Заменитель пакета app_links для Web.

class AppLinks {
  /// Stream для «горячих» ссылок — всегда пустой в Web.
  Stream<Uri?> get uriLinkStream => const Stream<Uri?>.empty();

  /// «Холодный» старт — всегда null, потому что в Web мы не используем app_links.
  Future<Uri?> getInitialLink() async {
    return null;
  }
}
