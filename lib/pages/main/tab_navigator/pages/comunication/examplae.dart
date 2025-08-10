import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swiper/config.dart';
import 'package:swiper/http/matches/matches_http.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/models/enums.dart';
import 'package:swiper/pages/main/chat_page/chat_page.dart';
import 'package:swiper/repositories/banner/bunner_repo.dart';
import 'package:swiper/repositories/likes/likes_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/widgets/bunner.dart';

// Пример виджета для отображения интереса с градиентной рамкой
class InterestItemCircular extends StatelessWidget {
  final String text;
  final EdgeInsets? padding;

  const InterestItemCircular({
    Key? key,
    required this.text,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Допустим, нужна градиентная обводка (border), а внутри — белый фон
    // Можно сделать "двойное" украшение: сначала градиент, потом отступ.
    return Container(
      margin: const EdgeInsets.only(right: 8, bottom: 8),
      padding: const EdgeInsets.all(2), // чтобы border был толще
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF857A6), // розово-фиолетовый
            Color(0xFF20BDFF), // голубой
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white, // фон внутри обводки
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class ExampleCard extends StatefulWidget {
  final UserMatchInfo user;
  final double offset;
  final PageController pageController;
  final CardSwiperController controller;

  const ExampleCard({
    required this.offset,
    required this.user,
    required this.pageController,
    required this.controller,
    Key? key,
  }) : super(key: key);

  @override
  State<ExampleCard> createState() => _ExampleCardState();
}

class _ExampleCardState extends State<ExampleCard> {
  UserInfo? fullInfo;
  bool reFavoriteIsProcessing = false;

  @override
  void didUpdateWidget(covariant ExampleCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.userId != widget.user.userId) {
      // Сброс информации о пользователе при смене карточки
      fullInfo = null;
    }
  }

  void getFullInfo() async {
    final result = await UserHttp().getUserInfo(widget.user.userId);
    if (result is UserInfo) {
      setState(() {
        fullInfo = result;
      });
    }
  }

  void _showSubscriptionBanner(BuildContext context) {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => const Bunner()));
  }

  /// Добавить/удалить из избранного
  void reFavorite() async {
    if (reFavoriteIsProcessing) return;
    reFavoriteIsProcessing = true;

    final bool hasSubscription = profileStore.userInfo?.isSubscription == true;
    final bool isMutual = widget.user.mutual;

    // Уже в избранном => удаляем
    if (widget.user.isFavarite) {
      MatchesHttp().deleteFavorite(widget.user.userId).then((value) {
        if (value == 0) {
          setState(() {
            widget.user.isFavarite = false;
          });
          likesStore.requiredUpdate = true;
        }
      }).whenComplete(() {
        reFavoriteIsProcessing = false;
        likesStore.requiredUpdateFavorite = true;
      });
      return;
    }

    // Иначе (не в избранном) => проверяем подписку/взаимность
    if (!hasSubscription && !isMutual) {
      reFavoriteIsProcessing = false;
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => const Bunner()));
      return;
    }

    // Если нет подписки, но mutual=true => проверяем лимит
    if (!hasSubscription) {
      final favoriteCount = likesStore.favoriteList.length;
      if (favoriteCount >= 10) {
        reFavoriteIsProcessing = false;
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => const Bunner()));
        return;
      }
    }

    // Добавляем
    MatchesHttp().addFavorite(widget.user.userId).then((value) {
      if (value == 0) {
        setState(() {
          widget.user.isFavarite = true;
        });
        likesStore.requiredUpdate = true;
      }
    }).whenComplete(() {
      reFavoriteIsProcessing = false;
      likesStore.requiredUpdateFavorite = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Внешний контейнер с тенью
    return Container(
      // Ставим borderRadius и boxShadow здесь,
      // чтобы тень не обрезалась ClipRRect'ом.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          // Тень карточки
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: PageView.builder(
          controller: widget.pageController,
          scrollDirection: Axis.vertical,
          itemCount: 2,
          itemBuilder: (context, index) {
            return (index == 0) ? _cardView() : _fullInfo();
          },
        ),
      ),
    );
  }

  Widget _cardView() {
    final bool right = widget.offset >= 80;
    final bool left = widget.offset <= -80;

    return Stack(
      children: [
        // Фото + ColorFiltered
        Positioned.fill(
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              left
                  ? const Color.fromARGB(70, 90, 159, 250)
                  : right
                      ? const Color.fromARGB(51, 248, 87, 165)
                      : const Color.fromARGB(0, 0, 0, 0),
              (left || right) ? BlendMode.color : BlendMode.plus,
            ),
            child: Image.network(
              "${AppConfig.baseAppUrl}${widget.user.avatarUrl}",
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color.fromARGB(255, 116, 200, 14),
                );
              },
            ),
          ),
        ),

        // Иконка «Избранное»
        Positioned(
          top: 20,
          right: 30,
          child: InkWell(
            onTap: reFavorite,
            child: Icon(
              widget.user.isFavarite ? Icons.favorite : Icons.favorite_outline,
              color: Colors.red,
              size: 40,
            ),
          ),
        ),

        // Информация внизу
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.only(left: 20, top: 5, bottom: 15),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.44),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(
                      builder: (context) {
                        final now = DateTime.now();
                        String ageString = "";
                        if (widget.user.dateOfBirth.isNotEmpty) {
                          final birthDate =
                              DateTime.parse(widget.user.dateOfBirth);
                          int age = now.year - birthDate.year;
                          if (now.month < birthDate.month ||
                              (now.month == birthDate.month &&
                                  now.day < birthDate.day)) {
                            age--;
                          }
                          ageString = age.toString();
                        }
                        return Text(
                          "${widget.user.firstName}, $ageString",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                    Row(
                      children: [
                        Container(
                          height: 5,
                          width: 5,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: widget.user.status == "online"
                                ? const Color.fromRGBO(58, 224, 0, 1)
                                : const Color.fromRGBO(255, 169, 39, 1),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          widget.user.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              // Кнопки свайпа
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      widget.controller.swipeLeft();
                    },
                    child: SvgPicture.asset("assets/svg/card_dis.svg"),
                  ),
                  const SizedBox(width: 13),
                  GestureDetector(
                    onTap: () {
                      final bool hasSubscription =
                          profileStore.userInfo?.isSubscription == true;
                      final bool isMutual = widget.user.mutual;

                      if (!hasSubscription && !isMutual) {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const Bunner()));
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatPage(
                            recipientId: widget.user.userId,
                          ),
                        ),
                      );
                    },
                    child: SvgPicture.asset("assets/svg/card_mess.svg"),
                  ),
                  const SizedBox(width: 13),
                  GestureDetector(
                    onTap: () {
                      widget.controller.swipeRight();
                    },
                    child: SvgPicture.asset("assets/svg/card_like.svg"),
                  ),
                ],
              ),
              const SizedBox(height: 17),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fullInfo() {
    if (fullInfo == null) {
      getFullInfo();
      return const Center(child: Text("загрузка..."));
    }

    final now = DateTime.now();
    int age = 0;
    if (fullInfo!.dateOfBirth.isNotEmpty) {
      final birthDate = DateTime.parse(fullInfo!.dateOfBirth);
      age = now.year - birthDate.year;
      if (now.month < birthDate.month ||
          (now.month == birthDate.month && now.day < birthDate.day)) {
        age--;
      }
    }

    // Собираем атрибуты
    final attrs = fullInfo!.attributes;
    List<String> attributeChips = [];
    if (attrs != null) {
      if (attrs.height != null) attributeChips.add("${attrs.height} см");
      if (attrs.smokingAttitude != null)
        attributeChips.add(attrs.smokingAttitude!.value);
      if (attrs.alcoholAttitude != null)
        attributeChips.add(attrs.alcoholAttitude!.value);
      if (attrs.childrenPreference != null)
        attributeChips.add(attrs.childrenPreference!.value);
      if (attrs.whatLookingFor != null)
        attributeChips.add(attrs.whatLookingFor!.value);
      if (attrs.appearance != null) attributeChips.add(attrs.appearance!.value);
      if (attrs.religion != null) attributeChips.add(attrs.religion!.value);
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${fullInfo!.firstName}, $age",
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 32),
          ),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 2),
              Text(
                "г. ${fullInfo!.cityName}",
                style: const TextStyle(
                    fontWeight: FontWeight.w400, fontSize: 14, height: 1),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (attributeChips.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              children: [
                for (final attr in attributeChips)
                  // Используем градиентный InterestItemCircular:
                  InterestItemCircular(text: attr),
              ],
            ),
            const SizedBox(height: 18),
          ],
          const Text(
            "Интересы",
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
          ),
          const SizedBox(height: 13),
          Wrap(
            children: [
              for (final interest in fullInfo!.interest)
                InterestItemCircular(text: interest.interestText),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            "Обо мне",
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
          ),
          const SizedBox(height: 13),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                fullInfo!.aboutMe,
                style: const TextStyle(
                    fontWeight: FontWeight.w400, fontSize: 12, height: 1.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
