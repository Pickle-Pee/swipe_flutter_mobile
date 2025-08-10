// lib/pages/interest.dart
import 'package:flutter/material.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/UI/interest/interest_item_circular.dart';
import 'package:swiper/pages/verification/verification.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/widgets/tab_navigator.dart';
import 'package:swiper/pages/auth/auth_page.dart';

class InterestPage extends StatefulWidget {
  final List<Interest> initialList;
  final bool inProfile;
  final Function? updateVIEW;

  const InterestPage({
    super.key,
    required this.initialList,
    required this.inProfile,
    this.updateVIEW,
  });

  @override
  State<InterestPage> createState() => _InterestPageState();
}

class _InterestPageState extends State<InterestPage> {
  final UserHttp userHttp = UserHttp(); // Создаём экземпляр UserHttp
  List<Interest> interests = [];
  List<int> variableInterestId = [];

  @override
  void initState() {
    super.initState();
    // Инициализируем выбранные интересы
    for (Interest interest in widget.initialList) {
      variableInterestId.add(interest.interestId);
    }

    // Получаем список всех доступных интересов
    userHttp.getListInterests().then((value) {
      setState(() {
        interests = value;
      });
    });
  }

  /// Добавляет интерес в список выбранных
  void addVariableInterest(int id) {
    if (variableInterestId.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Вы можете выбрать до 5 интересов")),
      );
      return;
    }

    setState(() {
      variableInterestId.add(id);
    });
  }

  /// Удаляет интерес из списка выбранных
  void deleteVariableInterest(int id) {
    setState(() {
      variableInterestId =
          variableInterestId.where((element) => element != id).toList();
    });
  }

  /// Сохраняет выбранные интересы пользователя
  void setUserInterests() async {
    if (variableInterestId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Выберите хотя бы один интерес")),
      );
      return;
    }

    try {
      int code = await userHttp.setUserInterest(variableInterestId);
      print("Set user interests response code: $code");

      if (code == 0) {
        String verify = await userHttp.checkVerify();
        print("Verification status after saving interests: $verify");

        String status = verify.contains('.') ? verify.split('.').last : verify;
        print("Extracted verification status: $status");

        if (widget.inProfile) {
          // Если мы в профиле, просто обновляем интересы локально
          List<Interest> newList = variableInterestId.map((id) {
            int index =
                interests.indexWhere((element) => element.interestId == id);
            return interests[index];
          }).toList();
          profileStore.editMeInterest(newList);
          Navigator.pop(context);
          if (widget.updateVIEW != null) {
            widget.updateVIEW!();
          }
        } else {
          // Если регистрация еще идет
          if (status == "approved" && code == 0) {
            // Перед переходом на TabNavigator обновляем профиль
            int res = await profileStore.getMeInfo();
            if (res == 0) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const TabNavigator(),
                ),
                (route) => false,
              );
            } else {
              // Если обновление профиля не удалось, можно решить, что делать дальше
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Не удалось обновить профиль")),
              );
            }
          } else if (status == "denied" || status == "pending") {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const VerificationPage(),
              ),
              (route) => false,
            );
          } else {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const AuthPage(),
              ),
              (route) => false,
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Ошибка при сохранении интересов")),
        );
      }
    } catch (e) {
      print("Ошибка при сохранении интересов: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Произошла ошибка: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Interest> variableInterests = [];
    List<Interest> notVariableInterests = [];

    for (Interest element in interests) {
      if (variableInterestId.contains(element.interestId)) {
        variableInterests.add(element);
      } else {
        notVariableInterests.add(element);
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.white,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 53),
                  child: const Column(
                    children: [
                      SizedBox(height: 40),
                      Text(
                        "Укажите интересы",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w400,
                          color: Color.fromRGBO(31, 41, 55, 1),
                        ),
                      ),
                      SizedBox(height: 25),
                      Text(
                        "Завершите настройку профиля и расскажите подробнее о своих интересах и предпочтениях\n(Выберите до 5 интересов)",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color.fromRGBO(31, 41, 55, 1),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Builder(builder: (context) {
                  if (interests.isEmpty) {
                    return const SizedBox(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Выбранные интересы
                        Container(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 5.0,
                            runSpacing: 5.0,
                            children: variableInterests.map((item) {
                              return GestureDetector(
                                onTap: () {
                                  deleteVariableInterest(item.interestId);
                                },
                                child: Stack(
                                  alignment: Alignment.centerRight,
                                  children: [
                                    InterestItemCircular(
                                      textButton: item.interestText,
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                        right: 30, // Оставляем место для иконки
                                        top: 5,
                                        bottom: 5,
                                      ),
                                    ),
                                    const Positioned(
                                      right: 10,
                                      bottom: 5,
                                      child: Icon(
                                        Icons.remove_circle,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                    )
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 40,
                          ),
                          color: Colors.grey,
                        ),
                        // Доступные для выбора интересы
                        Opacity(
                          opacity: variableInterestId.length >= 5 ? 0.4 : 1,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            child: Wrap(
                              spacing: 5.0,
                              runSpacing: 5.0,
                              children: notVariableInterests.map((item) {
                                return GestureDetector(
                                  onTap: () {
                                    if (variableInterestId.length >= 5) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              "Вы можете выбрать до 5 интересов"),
                                        ),
                                      );
                                      return;
                                    }
                                    addVariableInterest(item.interestId);
                                  },
                                  child: Stack(
                                    alignment: Alignment.centerRight,
                                    children: [
                                      // Используем InterestItemCircular без фиксированной ширины
                                      InterestItemCircular(
                                        textButton: item.interestText,
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                          right:
                                              30, // Оставляем место для иконки
                                          top: 5,
                                          bottom: 5,
                                        ),
                                      ),
                                      // Иконка добавления
                                      const Positioned(
                                        right: 10,
                                        bottom: 5,
                                        child: Icon(
                                          Icons.add_circle,
                                          color: Colors.green,
                                          size: 20,
                                        ),
                                      )
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          // Кнопка "Продолжить" с градиентной рамкой
          Padding(
            padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
            child: GradientButton(
              onTap: setUserInterests,
              textButton: "Продолжить",
              isGradientBorder:
                  true, // Устанавливаем флаг для градиентной рамки
              textStyle: const TextStyle(
                color: Colors
                    .black, // Устанавливаем чёрный цвет текста для видимости
                fontSize: 16, // Размер текста
                fontWeight: FontWeight.bold, // Жирность текста
              ),
              backgroundColor:
                  Colors.white, // Устанавливаем белый фон внутри рамки
            ),
          ),
        ],
      ),
    );
  }
}
