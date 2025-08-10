import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:swiper/helpers/promo_utils.dart';
import 'package:swiper/pages/subscription/subscription_promo_bunner.dart';
import 'package:url_launcher/url_launcher.dart';

// Ваши импорты:
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/auth/login_page/login_page.dart';
import 'package:swiper/pages/auth/reg_page/reg_page.dart';
import 'package:swiper/pages/interest/interest.dart';
import 'package:swiper/pages/verification/verification.dart';
import 'package:swiper/widgets/tab_navigator.dart';

// Импортируем глобальную переменную cameFromLanding
import 'package:swiper/main.dart' show cameFromLanding;

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final UserHttp userHttp = UserHttp();

  // Метод, вызываемый после успешного логина/регистрации
  void _onAuthSuccess() async {
    int code = await userHttp.refresh();
    if (code != 0) {
      // Не удалось авторизоваться -> снова на AuthPage
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const AuthPage()),
        (route) => false,
      );
      return;
    }

    // Если токен валиден — загружаем интересы
    List<Interest> userInterests = await userHttp.getUserInterest();
    if (userInterests.isEmpty) {
      // Если интересы не выбраны, перенаправляем на InterestPage
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => InterestPage(
            initialList: [],
            inProfile: false,
          ),
        ),
        (route) => false,
      );
      return;
    }

    // Проверяем статус верификации
    String verify = await userHttp.checkVerify();
    String status = verify.contains('.') ? verify.split('.').last : verify;

    if (status == "approved") {
      // Проверяем, есть ли подписка
      bool hasSubscription = await userHttp.checkSubscription();

      // ---- САМАЯ ГЛАВНАЯ ЛОГИКА ----
      // Если нет подписки => хотим показать баннер (один раз)
      // Убираем любую логику cameFromLanding, теперь показываем ВСЕГДА для новеньких
      if (!hasSubscription) {
        // Смотрим, показывали ли уже баннер на этом устройстве
        bool alreadyShown = await PromoUtils.hasShownPromo();
        if (!alreadyShown) {
          // Переходим на PromoBannerScreen
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const PromoBannerScreen()),
            (route) => false,
          );
          return;
          // Если хотите, можно setShownPromo(true) прямо здесь
          // или внутри самого PromoBannerScreen.
        }
      }
      // Если подписка есть ИЛИ уже показывали баннер, идём на TabNavigator
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const TabNavigator()),
        (route) => false,
      );
    } else if (status == "denied" || status == "pending") {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const VerificationPage()),
        (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const AuthPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        toolbarHeight: 0,
      ),
      body: SafeArea(
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 53),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  const SizedBox(height: 150),
                  SvgPicture.asset("assets/svg/app_logo.svg"),
                  const SizedBox(height: 20),
                  const Text(
                    "СВАЙП",
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 154),
                  InkWell(
                    onTap: () async {
                      // После возвращения из LoginPage вызываем _onAuthSuccess
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()),
                      ).then((_) => _onAuthSuccess());
                    },
                    child: const GradientButton(
                      textButton: "Войти",
                    ),
                  ),
                  const SizedBox(height: 5),
                  InkWell(
                    onTap: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const RegistrationPage()),
                      ).then((_) => _onAuthSuccess());
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 40,
                      child: const Text(
                        "Зарегистрироваться",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color.fromRGBO(0, 154, 218, 1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text(
                    'Продолжая, вы принимаете условия ',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () async {
                          const url = 'https://swipe-app.ru/terms';
                          if (await canLaunch(url)) {
                            await launch(url);
                          } else {
                            throw 'Could not launch $url';
                          }
                        },
                        child: const Text(
                          'Соглашения',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color.fromRGBO(0, 154, 218, 1),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const Text(
                        ' и ',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      InkWell(
                        onTap: () async {
                          const url = 'https://swipe-app.ru/privacy';
                          if (await canLaunch(url)) {
                            await launch(url);
                          } else {
                            throw 'Could not launch $url';
                          }
                        },
                        child: const Text(
                          'Политику конфиденциальности',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color.fromRGBO(0, 154, 218, 1),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
