import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/repositories/banner/bunner_repo.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/storage/token_storage.dart';
import 'package:swiper/widgets/app_header.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool exitProcess = false;
  bool deleteProcess = false;

  void exitProfileDelegate() async {
    if (exitProcess) {
      return;
    }
    exitProcess = true;
    profileStore.clearRepository();
    await TokenStorage().clearTokens();
    bunnerRepo.dispose();
    chatStore.clearRepository();
    Navigator.pushNamedAndRemoveUntil(context, "/auth", (route) => false);
  }

  void deleteProfileDelegate() async {
    if (deleteProcess) {
      return;
    }
    deleteProcess = true;
    int result = await UserHttp().deleteUser();
    if (result != 0) {
      deleteProcess = false;
      return;
    }
    profileStore.clearRepository();
    await TokenStorage().clearTokens();
    bunnerRepo.dispose();
    chatStore.clearRepository();
    Navigator.pushNamedAndRemoveUntil(context, "/auth", (route) => false);
  }

  void exitProfile() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Выход из профиля",
            style: TextStyle(color: Color.fromRGBO(216, 83, 83, 1)),
          ),
          content: const Text("Вы действительно хотите выйти из профиля?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Нет",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                exitProfileDelegate();
              },
              child: const Text(
                "Да",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        );
      },
    );
  }

  void deleteProfile() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Удаление профиля",
            style: TextStyle(color: Color.fromRGBO(216, 83, 83, 1)),
          ),
          content: const Text(
            "Вы действительно хотите удалить профиль?\n\nЭТО УДАЛИТ ВСЕ ВАШИ ПОЛЬЗОВАТЕЛЬСКИЕ ДАННЫЕ!!!",
            style: TextStyle(color: Colors.red),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Нет",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                deleteProfileDelegate();
              },
              child: const Text(
                "Да",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Метод, который открывает экран "О приложении"
  void openAbout() {
    Navigator.pushNamed(context, "/about");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: AppHeader(
          title: "Настройки",
          leading: IconButton(
            icon: SvgPicture.asset(
              "assets/svg/back.svg",
              color: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 5),

          // Пункт меню "Выйти из профиля"
          GestureDetector(
            onTap: exitProfile,
            child: Container(
              height: 54,
              alignment: Alignment.centerLeft,
              width: double.infinity,
              margin: const EdgeInsets.only(left: 20, right: 20),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color.fromRGBO(229, 229, 229, 1)),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Выйти из профиля",
                    style: TextStyle(
                      color: Color.fromRGBO(216, 83, 83, 1),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Icon(
                    Icons.logout,
                    color: Color.fromRGBO(216, 83, 83, 1),
                    size: 24,
                  )
                ],
              ),
            ),
          ),

          // Пункт меню "Удалить профиль"
          GestureDetector(
            onTap: deleteProfile,
            child: Container(
              height: 54,
              alignment: Alignment.centerLeft,
              width: double.infinity,
              margin: const EdgeInsets.only(left: 20, right: 20),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color.fromRGBO(229, 229, 229, 1)),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Удалить профиль",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: 24,
                  )
                ],
              ),
            ),
          ),

          // ----------------------------------------
          // Пункт меню "О приложении" (добавляем)
          // ----------------------------------------
          GestureDetector(
            onTap: openAbout, // выносим логику в отдельный метод
            child: Container(
              height: 54,
              alignment: Alignment.centerLeft,
              width: double.infinity,
              margin: const EdgeInsets.only(left: 20, right: 20),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color.fromRGBO(229, 229, 229, 1)),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "О приложении",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Icon(
                    Icons.info_outline,
                    color: Colors.blueGrey,
                    size: 24,
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
