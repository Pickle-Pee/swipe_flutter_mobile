// lib/main.dart

import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:appmetrica_plugin/appmetrica_plugin.dart'
    if (dart.library.html) 'appmetrica_stub.dart';
import 'package:camera/camera.dart'
    if (dart.library.html) 'camera_stub.dart';
import 'package:app_links/app_links.dart'
    if (dart.library.html) 'app_links_stub.dart';
import 'package:swiper/pages/main/tab_navigator/pages/comunication/swiper.dart';
import 'package:swiper/pages/settigs/about_screen.dart';
import 'package:swiper/pages/settigs/settings.dart';

import 'firebase_options.dart';
import 'package:swiper/widgets/tab_navigator.dart';
import 'package:swiper/pages/auth/auth_page.dart';
import 'package:swiper/pages/auth/login_page/login_page.dart';
import 'package:swiper/pages/interest/interest.dart';
import 'package:swiper/pages/loader/loader.dart';
import 'package:swiper/pages/subscription/subscription_promo_bunner.dart';
import 'package:swiper/pages/user_attributes/user_attributes.dart';
import 'package:swiper/pages/verification/verification.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

late List<CameraDescription> cameras;
bool cameFromLanding = false;
late AppLinks _appLinks;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // AppMetrica для нативных
  if (!kIsWeb) {
    AppMetrica.activate(AppMetricaConfig("00ccf0d9-1712-4466-9660-191f9feefa2e"));
  }

  // Firebase
  if (kIsWeb) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } else {
    await Firebase.initializeApp();
  }

  // Камеры
  if (!kIsWeb) {
    cameras = await availableCameras();
  } else {
    cameras = <CameraDescription>[];
  }

  // Deep links
  if (!kIsWeb) {
    await initDeepLinks();
  }

  // Запускаем приложение в защищённой зоне, чтобы перехватывать необработанные ошибки
  runZonedGuarded(() {
    runApp(const MyApp());
  }, (error, stack) {
    debugPrint('Unhandled main error: $error\n$stack');
  });
}

Future<void> initDeepLinks() async {
  _appLinks = AppLinks();

  _appLinks.uriLinkStream.listen(
    (Uri? uri) {
      if (uri != null) _handleDeepLink(uri);
    },
    onError: (err) {
      debugPrint("Ошибка в app_links: $err");
    },
  );

  final Uri? initialUri = await _appLinks.getInitialLink();
  if (initialUri != null) _handleDeepLink(initialUri);
}

void _handleDeepLink(Uri uri) {
  debugPrint("Получили deep link: $uri");
  if (uri.scheme == 'swipe' && uri.host == 'promo') {
    final landingParam = uri.queryParameters['landingPromo'];
    if (landingParam == '1') {
      cameFromLanding = true;
      debugPrint("cameFromLanding = true (app_links)!");
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'СВАЙП',
      navigatorKey: navigatorKey,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ru')],
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
        useMaterial3: true,
      ),
      routes: {
        "/loader": (c) => const MainLoader(),
        "/auth": (c) => const AuthPage(),
        "/login": (c) => const LoginPage(),
        "/swiper": (c) => Swiper(listUserMatchInfo: const []),
        "/tab": (c) => const TabNavigator(),
        "/verification": (c) => const VerificationPage(),
        "/interest": (c) => const InterestPage(initialList: [], inProfile: false),
        "/attributes": (c) => const AttributesScreen(),
        "/about": (c) => const AboutScreen(),
        "/settings": (c) => const Settings(),
        "/promo": (c) => const PromoBannerScreen(),
      },
      initialRoute: "/loader",
    );
  }
}
