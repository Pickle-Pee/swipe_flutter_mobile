// like_item.dart
import 'package:flutter/material.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/config.dart';
import 'package:swiper/pages/main/chat_page/chat_page.dart';
import 'package:swiper/repositories/likes/likes_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/widgets/bunner.dart';

class LikeItem extends StatelessWidget {
  final CardInfo cardInfo;
  final bool showChatButton; // Новый параметр

  const LikeItem({
    super.key,
    required this.cardInfo,
    this.showChatButton = true, // По умолчанию кнопка отображается
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      padding: const EdgeInsets.all(5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Builder(builder: (context) {
              if (cardInfo.avatarUrl == null || cardInfo.avatarUrl!.isEmpty) {
                return Container(
                  width: MediaQuery.of(context).size.width / 3,
                  height: MediaQuery.of(context).size.width / 3,
                  color: const Color.fromARGB(255, 235, 231, 231),
                  alignment: Alignment.center,
                  child: Text(
                    cardInfo.firstName[0],
                    style: const TextStyle(fontSize: 50),
                  ),
                );
              }
              return Image.network(
                "${AppConfig.baseAppUrl}${cardInfo.avatarUrl!}",
                width: MediaQuery.of(context).size.width / 3,
                height: MediaQuery.of(context).size.width / 3,
                fit: BoxFit.cover, // Корректное отображение изображения
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color.fromARGB(255, 235, 231, 231),
                  width: MediaQuery.of(context).size.width / 3,
                  height: MediaQuery.of(context).size.width / 3,
                  alignment: Alignment.center,
                  child: const Icon(Icons.error),
                ),
              );
            }),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 11, right: 0),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 255, 255, 255),
              ),
              child: Builder(builder: (context) {
                final now = DateTime.now();
                String ageString = "";
                if (cardInfo.dateOfBirth.isNotEmpty) {
                  DateTime birthDate = DateTime.parse(cardInfo.dateOfBirth);
                  int age = now.year - birthDate.year;
                  if (now.month < birthDate.month ||
                      (now.month == birthDate.month &&
                          now.day < birthDate.day)) {
                    age--;
                  }
                  ageString = age.toString();
                }
                String status = cardInfo.status;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${cardInfo.firstName}, $ageString",
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 20,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(7),
                            color: status == "online"
                                ? const Color.fromRGBO(58, 224, 0, 1)
                                : const Color.fromRGBO(255, 169, 39, 1),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          status,
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 10,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 15),
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          "г. ${cardInfo.cityName}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 10,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Container(
                      height: 1,
                      width: MediaQuery.of(context).size.width / 3 * 2 - 51,
                      color: const Color.fromRGBO(185, 185, 185, 1),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Обо мне",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 13),
                    Container(
                      constraints:
                          const BoxConstraints(minHeight: 30, maxHeight: 100),
                      child: Text(
                        cardInfo.aboutMe ?? "",
                        style: const TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 8,
                        ),
                      ),
                    ),
                    if (showChatButton)
                      const SizedBox(height: 10), // Отступ перед кнопкой
                    if (showChatButton)
                      GradientButton(
                        onTap: () {
                          // 1) Получаем isSubscription текущего пользователя (из profileStore),
                          //    а также cardInfo.mutual (добавьте его в модель, если нужно).
                          final bool hasSubscription =
                              profileStore.userInfo?.isSubscription == true;
                          final bool isMutual = cardInfo
                              .mutual; // <-- убедитесь, что поле mutual у вас есть.

                          // 2) Условие: "пользователь может писать, если (hasSubscription == true) или (mutual == true)"
                          //    => иначе показываем промо-баннер
                          if (!hasSubscription && !isMutual) {
                            // Показываем PromoBannerScreen (или ваш способ)
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const Bunner()),
                            );
                            return;
                          }

                          // Иначе — открываем чат
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatPage(
                                recipientId: cardInfo.id,
                              ),
                            ),
                          );
                        },
                        child: const Text("Перейти в чат"),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
