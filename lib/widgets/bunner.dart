import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swiper/UI/gradient_border/gradient_border.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/helpers/payments_helper.dart';
import 'package:swiper/models/subscription.dart';
import 'package:swiper/repositories/profile/profile.dart'; // <-- Чтобы использовать profileStore
import 'package:swiper/storage/token_storage.dart';
import 'package:swiper/widgets/promo_subscription_success_screen.dart';

class Bunner extends StatefulWidget {
  const Bunner({super.key});

  @override
  State<Bunner> createState() => _BunnerState();
}

class _BunnerState extends State<Bunner> {
  int currentPage = 0;
  int? selectedSubscriptionId;
  late Timer timer;
  final PageController _pageController = PageController();
  final PaymentsHelper _paymentsHelper = PaymentsHelper();

  List<Subscription> allSubscriptions = [];
  List<Subscription> subscriptions = [];

  bool isLoading = true; // загрузка подписок
  bool isProcessing = false; // процесс активации
  bool isUserLoading = false; // загрузка профиля

  @override
  void initState() {
    super.initState();
    _startAutoSlide();

    // 1) Загружаем инфо о пользователе, если ещё нет
    _loadProfileIfNeeded();
  }

  Future<void> _loadProfileIfNeeded() async {
    if (profileStore.userInfo == null) {
      setState(() {
        isUserLoading = true;
      });

      await profileStore.getMeInfo();
      // Теперь profileStore.userInfo != null, если всё ок

      setState(() {
        isUserLoading = false;
      });
    }
    // После загрузки профиля -> загружаем подписки
    await _loadSubscriptions();
  }

  @override
  void dispose() {
    timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  /// Загружает все подписки (после загрузки профиля)
  Future<void> _loadSubscriptions() async {
    try {
      final accessToken = await TokenStorage().getAccessToken();
      if (accessToken == null) {
        throw Exception('Отсутствует токен доступа');
      }

      final fetchedSubscriptions = await _paymentsHelper.fetchSubscriptions();
      // Фильтруем «промо» (например, name == "Promo")
      final filteredSubs =
          fetchedSubscriptions.where((sub) => sub.name != "Promo").toList();

      setState(() {
        allSubscriptions = fetchedSubscriptions;
        subscriptions = filteredSubs;
        if (subscriptions.isNotEmpty) {
          selectedSubscriptionId = subscriptions.first.id;
        }
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint('Ошибка загрузки подписок: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка загрузки подписок: $e")),
      );
    }
  }

  void _startAutoSlide() {
    timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_pageController.hasClients) {
        int nextPage = currentPage + 1;
        if (nextPage >= 5) nextPage = 0;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.linear,
        );
      }
    });
  }

  void _onPageChanged(int value) {
    setState(() {
      currentPage = value;
    });
  }

  /// Активируем подписку
  Future<void> _activateSubscription() async {
    if (selectedSubscriptionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Пожалуйста, выберите подписку")),
      );
      return;
    }

    setState(() {
      isProcessing = true;
    });

    try {
      // Вызываем метод PaymentsHelper.activateSubscription
      await _paymentsHelper.activateSubscription(
        context: context,
        subscriptionId: selectedSubscriptionId!,
      );

      // После УСПЕШНОГО завершения покупки переходим на экран успеха:
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const PromoSubscriptionSuccessScreen(),
        ),
      );
    } catch (e) {
      debugPrint('Ошибка при активации подписки: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка при активации подписки: $e")),
      );
    } finally {
      setState(() {
        isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Если профиль всё ещё грузится
    if (isUserLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    // Если профиль уже загружен, но подписки грузятся
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: null,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.close,
              size: 30,
              color: Color.fromARGB(255, 88, 88, 86),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bunner_background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Text(
                "Активируйте VIP",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),

              // Карусель
              SizedBox(
                height: 136,
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    return _pageItem(
                        "Узнайте кто добавил\nвас в избранные", index);
                  },
                ),
              ),
              const SizedBox(height: 12),
              _buildPageIndicator(),
              const SizedBox(height: 70),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Список подписок (без промо)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: subscriptions.length,
                      itemBuilder: (context, index) {
                        final sub = subscriptions[index];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedSubscriptionId = sub.id;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            child: GradientBorder(
                              colors: selectedSubscriptionId == sub.id
                                  ? [
                                      const Color.fromRGBO(248, 87, 166, 1),
                                      const Color.fromRGBO(32, 189, 255, 1),
                                    ]
                                  : [
                                      const Color.fromRGBO(240, 240, 240, 1),
                                      const Color.fromRGBO(240, 240, 240, 1),
                                    ],
                              backgroundColor: selectedSubscriptionId == sub.id
                                  ? Colors.white
                                  : const Color.fromRGBO(240, 240, 240, 1),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 21),
                              height: 95,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Название + фичи
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sub.name,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        sub.features,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                          color: Color.fromRGBO(0, 154, 218, 1),
                                        ),
                                      )
                                    ],
                                  ),
                                  Text(
                                    "${sub.price.toInt()} ₽",
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 200),

                    // Кнопка "Активировать"
                    isProcessing
                        ? const CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.blue),
                          )
                        : GradientButton(
                            textButton: "Активировать",
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                            isGradientBorder: true,
                            height: 55.0,
                            onTap: _activateSubscription,
                          ),

                    const SizedBox(height: 40),

                    // Текст условий
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Больше информации доступно в ",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey[800],
                              ),
                            ),
                            Text(
                              "Пользовательском соглашении",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Color.fromRGBO(0, 154, 218, 1),
                              ),
                            ),
                            Text(
                              " и ",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Правилах оказания услуг.",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Color.fromRGBO(0, 154, 218, 1),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Container(
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (i) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 5),
            height: 5,
            width: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: currentPage == i
                  ? const Color.fromRGBO(212, 212, 212, 1)
                  : const Color.fromRGBO(240, 240, 240, 1),
            ),
          );
        }),
      ),
    );
  }

  Widget _pageItem(String text, int index) {
    Color color;
    switch (index) {
      case 0:
        color = const Color.fromRGBO(255, 247, 228, 1);
        break;
      case 1:
        color = const Color.fromRGBO(225, 255, 255, 1);
        break;
      case 2:
        color = const Color.fromRGBO(255, 231, 251, 1);
        break;
      case 3:
        color = const Color.fromRGBO(224, 255, 233, 1);
        break;
      case 4:
        color = const Color.fromRGBO(229, 237, 253, 1);
        break;
      default:
        color = Colors.white;
    }

    return Container(
      height: 136,
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        children: [
          Container(
            width: MediaQuery.of(context).size.width,
            height: double.infinity,
            padding: const EdgeInsets.only(left: 32),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SvgPicture.asset("assets/svg/bunner_${index + 1}.svg"),
          ),
        ],
      ),
    );
  }
}
