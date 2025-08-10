import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/pages/auth/auth_page.dart';
import 'package:swiper/repositories/banner/bunner_repo.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/storage/token_storage.dart';

class ScenePreview extends StatefulWidget {
  final Function() nextPage;
  const ScenePreview({super.key, required this.nextPage});

  @override
  State<ScenePreview> createState() => _ScenePreviewState();
}

class _ScenePreviewState extends State<ScenePreview> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            const SizedBox(height: 50),
            Flexible(
              child: Text(
                "Подтвердите аккаунт",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width > 320 ? 24 : 20,
                    fontWeight: FontWeight.w400,
                    color: const Color.fromRGBO(31, 41, 55, 1)),
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: Text(
                "Это позволит пользователям убедиться, что вы живой человек, подтвержденный аккаунт вызывает больше доверия!",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width > 320 ? 14 : 12,
                    fontWeight: FontWeight.w400,
                    color: const Color.fromRGBO(31, 41, 55, 1)),
              ),
            ),
            const Spacer(),
            SvgPicture.asset(
              "assets/svg/verify.svg",
              height: MediaQuery.of(context).size.height * 0.3,
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                widget.nextPage();
              },
              child: const GradientButton(textButton: "Начать"),
            ),
            const SizedBox(
              height: 5,
            ),
            InkWell(
              onTap: () async {
                profileStore.clearRepository();
                await TokenStorage().clearTokens();
                bunnerRepo.dispose();
                chatStore.clearRepository();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AuthPage(),
                  ),
                  (route) => false,
                );
              },
              child: Container(
                alignment: Alignment.center,
                height: 40,
                child: const Text(
                  "Отказаться и выйти",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color.fromRGBO(0, 154, 218, 1)),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
