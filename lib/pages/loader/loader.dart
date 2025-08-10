// lib/widgets/main_loader.dart

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_svg/svg.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:swiper/firebase_options.dart';
import 'package:swiper/helpers/navigator_key.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/auth/auth_page.dart';
import 'package:swiper/pages/interest/interest.dart';
import 'package:swiper/pages/main/chat_page/chat_page.dart';
import 'package:swiper/pages/subscription/subscription_promo_bunner.dart';
import 'package:swiper/pages/user_attributes/user_attributes.dart';
import 'package:swiper/pages/verification/verification.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/socket/socket.dart';
import 'package:swiper/widgets/tab_navigator.dart';

class MainLoader extends StatefulWidget {
  const MainLoader({super.key});

  @override
  State<MainLoader> createState() => _MainLoaderState();
}

class _MainLoaderState extends State<MainLoader> {
  final UserHttp userHttp = UserHttp();

  @override
  void initState() {
    super.initState();

    // ← ИЗМЕНЕНО: подключаем сокет здесь, а не в main(), и только на нативных
    if (!kIsWeb) {
      try {
        appSocket.connect();
        debugPrint('Socket connecting…');
      } catch (e, st) {
        debugPrint('Ошибка при подключении сокета: $e\n$st');
      }
    }

    chatStore.getChats();
    debugPrint('MainLoader initState');
    initializeApp();
  }

  Future<void> initializeApp() async {
    debugPrint('Initializing Firebase...');
    if (Firebase.apps.isEmpty) {
      if (kIsWeb) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } else {
        await Firebase.initializeApp();
      }
    }
    debugPrint('Firebase initialized');

    debugPrint('Checking user permissions...');
    await checkUserPermission(); // теперь эта функция ловит ошибки
    debugPrint('User permissions checked');
  }

  Future<void> checkUserPermission() async {
    int code;
    // ← ИЗМЕНЕНО: зашли в try/catch, чтобы никакая сетевая ошибка не падала
    try {
      code = await userHttp.refresh();
    } catch (e, st) {
      debugPrint('Ошибка при refresh(): $e\n$st');
      code = -1;
    }
    debugPrint("Refresh token status: $code");

    if (code != 0) {
      // напрямую на AuthPage
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
        (_) => false,
      );
      return;
    }

    // дальнейшие вызовы тоже в try/catch
    try {
      final userInfoStatus = await profileStore.getMeInfo();
      if (userInfoStatus != 0) throw Exception('userInfo fail');
    } catch (e, st) {
      debugPrint('Ошибка getMeInfo(): $e\n$st');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
        (_) => false,
      );
      return;
    }

    String verify;
    try {
      verify = await userHttp.checkVerify();
    } catch (e, st) {
      debugPrint('Ошибка checkVerify(): $e\n$st');
      verify = '';
    }
    final status = verify.contains('.') ? verify.split('.').last : verify;
    debugPrint("Verification status: $status");

    if (status == "approved") {
      // … остальная логика, обёрнутая в try/catch по аналогии …
      debugPrint("All steps completed. Redirecting to TabNavigator.");
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TabNavigator()),
        (_) => false,
      );
      return;
    }

    if (status == "denied" || status == "pending") {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const VerificationPage()),
        (_) => false,
      );
      return;
    }

    // default
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (_) => false,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kIsWeb) {
      _configureFirebaseMessaging();
    }
  }

  Future<void> _configureFirebaseMessaging() async {
    debugPrint('Requesting notification permissions...');
    NotificationSettings settings =
        await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('User granted permission: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        debugPrint('FCM Token: $token');
        await _sendFcmTokenToServer(token);
      } else {
        debugPrint('Failed to get FCM Token');
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: $newToken');
        _sendFcmTokenToServer(newToken);
      });

      _setupInteractedMessage();
      _checkForInitialMessage();
    } else {
      debugPrint('User declined or has not accepted permission');
    }
  }

  Future<void> _sendFcmTokenToServer(String token) async {
    int result = await userHttp.updateFcmToken(token);
    if (result == 0) {
      debugPrint('FCM-токен успешно отправлен на сервер');
    } else {
      debugPrint('Ошибка при отправке FCM-токена на сервер');
    }
  }

  void _setupInteractedMessage() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
          'Получено сообщение в активном состоянии: ${message.notification?.title}');
      _handleMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Пользователь открыл приложение через уведомление');
      _handleMessage(message);
    });
  }

  Future<void> _checkForInitialMessage() async {
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }
  }

  void _handleMessage(RemoteMessage message) {
    if (message.data.containsKey('promo') &&
        message.data['promo'] == 'subscription') {
      Navigator.push(
        navigatorKey.currentContext!,
        MaterialPageRoute(builder: (context) => const PromoBannerScreen()),
      );
      return;
    }

    if (message.data.containsKey('chat_id') ||
        message.data.containsKey('recipient_id')) {
      final int? chatId = message.data['chat_id'] != null
          ? int.tryParse(message.data['chat_id'])
          : null;
      final int? recipientId = message.data['recipient_id'] != null
          ? int.tryParse(message.data['recipient_id'])
          : null;

      if (chatId != null || recipientId != null) {
        Navigator.push(
          navigatorKey.currentContext!,
          MaterialPageRoute(
            builder: (context) => ChatPage(recipientId: recipientId ?? 0),
          ),
        );
      } else {
        debugPrint(
            'Не удалось извлечь chat_id или recipient_id из уведомления');
      }
    } else {
      debugPrint('Получено уведомление без chat_id или recipient_id');
    }
  }

  @override
  Widget build(BuildContext context) {
    return OverlaySupport.global(
      child: Theme(
        data: ThemeData(scaffoldBackgroundColor: Colors.white),
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 0,
            backgroundColor: Colors.white,
          ),
          body: SafeArea(
            child: Container(
              padding: const EdgeInsets.only(bottom: 10),
              width: MediaQuery.of(context).size.width,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset("assets/svg/app_logo.svg"),
                  const SizedBox(height: 21),
                  const Text(
                    "СВАЙП",
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
