import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:swiper/config.dart';
import 'package:swiper/http/matches/matches_http.dart';
import 'package:swiper/pages/main/tab_navigator/pages/comunication/examplae.dart';
import 'package:swiper/repositories/likes/likes_repo.dart';

class Swiper extends StatefulWidget {
  final List<UserMatchInfo> listUserMatchInfo;

  const Swiper({
    Key? key,
    required this.listUserMatchInfo,
  }) : super(key: key);

  @override
  State<Swiper> createState() => _SwiperState();
}

class _SwiperState extends State<Swiper> {
  final CardSwiperController _controller = CardSwiperController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: widget.listUserMatchInfo.isEmpty
          ? const Center(
              child: Text(
                "Тут пока пусто, но скоро\nтут появятся новые симпатии.",
                textAlign: TextAlign.center,
              ),
            )
          : CardSwiper(
              controller: _controller,
              cardsCount: widget.listUserMatchInfo.length,
              // Ключевая часть: не крутим по кругу
              isLoop: false,
              // Основной хак - проверка индексов и возврат пустого виджета при выходе за границы
              cardBuilder: (context, index, hT, vT) {
                // Лог или проверка
                // print("cardBuilder => index=$index length=${widget.listUserMatchInfo.length}");

                if (index < 0 || index >= widget.listUserMatchInfo.length) {
                  // Возвращаем пустой, чтобы не упасть
                  // print("cardBuilder => index out of range => returning SizedBox");
                  return const SizedBox();
                }

                // Предпрогрузка следующего изображения, если есть
                if (index + 1 < widget.listUserMatchInfo.length) {
                  precacheImage(
                    CachedNetworkImageProvider(
                      _getFullImageUrl(
                          widget.listUserMatchInfo[index + 1].avatarUrl),
                    ),
                    context,
                  );
                }

                return ExampleCard(
                  user: widget.listUserMatchInfo[index],
                  offset: hT.toDouble(),
                  pageController:
                      PageController(), // Здесь можно свой контроллер
                  controller: _controller,
                );
              },
              // Обработка свайпов
              onSwipe: _onSwipe,
              // Когда все карты закончены
              onEnd: _onEnd,
              // Остальные настройки
              maxAngle: 15.0,
              threshold: 80,
              duration: const Duration(milliseconds: 150),
              numberOfCardsDisplayed: 1,
              // Разрешаем свайпы влево/вправо (или bottom, как вам надо)
              direction: CardSwiperDirection.bottom,
              allowedSwipeDirection: const AllowedSwipeDirection.only(
                up: false,
                left: true,
                right: true,
                down: false,
              ),
              backCardOffset: const Offset(0, 35),
              padding: const EdgeInsets.only(
                top: 13,
                bottom: 20,
                left: 20,
                right: 21,
              ),
            ),
    );
  }

  Future<bool> _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) async {
    // print("onSwipe => previousIndex=$previousIndex length=${widget.listUserMatchInfo.length}");

    // Если индекс вне диапазона, игнорируем
    if (previousIndex < 0 || previousIndex >= widget.listUserMatchInfo.length) {
      // print("onSwipe => index out of range => ignoring");
      return false; // или true — смотря что вы хотите
    }

    // Иначе выполняем like/dislike
    final userId = widget.listUserMatchInfo[previousIndex].userId;
    if (direction == CardSwiperDirection.left) {
      final result = await MatchesHttp().dislike(userId);
      if (result == 0) {
        likesStore.requiredUpdate = true;
      }
    } else if (direction == CardSwiperDirection.right) {
      final result = await MatchesHttp().like(userId);
      if (result == 0) {
        likesStore.requiredUpdate = true;
      }
    }

    // Безопасно удаляем карточку
    setState(() {
      if (previousIndex < widget.listUserMatchInfo.length) {
        widget.listUserMatchInfo.removeAt(previousIndex);
      }
    });

    return true;
  }

  void _onEnd() {
    // print("All cards finished. listUserMatchInfo.length=${widget.listUserMatchInfo.length}");
  }

  String _getFullImageUrl(String? relativeUrl) {
    if (relativeUrl == null || relativeUrl.isEmpty) return "";
    if (!relativeUrl.startsWith("http")) {
      return "${AppConfig.baseAppUrl}$relativeUrl";
    }
    return relativeUrl;
  }
}
