import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
// Импортируем ваш GradientButton
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/helpers/promo_utils.dart';
import 'package:swiper/http/subscriptions/subscription_http.dart';
import 'package:swiper/widgets/promo_subscription_success_screen.dart';

class PromoBannerScreen extends StatelessWidget {
  const PromoBannerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Градиент с нужными цветами (HEX: #F857A6 и #20BDFF)
    final Gradient mainGradient = const LinearGradient(
      colors: <Color>[
        Color(0xFFF857A6), // розовый
        Color(0xFF20BDFF), // голубой
      ],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // Stack для фона и элементов поверх
        child: Stack(
          children: [
            // -- Фон с иконками --
            Positioned.fill(
              child: Image.asset(
                'assets/images/bunner_background.png',
                fit: BoxFit.cover,
              ),
            ),

            // -- Крестик в правом верхнем углу --
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: () async {
                  // 1) Отмечаем, что промо уже показывалось
                  await PromoUtils.setShownPromo(true);

                  // 2) Закрываем экран и переходим на /tab
                  Navigator.pushReplacementNamed(context, '/tab');
                },
                child: const Icon(
                  Icons.close,
                  size: 32,
                  color: Colors.black87,
                ),
              ),
            ),

            // -- Основной контент (по центру, прокручиваемый) --
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Логотип
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.transparent,
                      child: SvgPicture.asset(
                        'assets/svg/app_logo.svg',
                        width: 80,
                        height: 80,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Заголовок «СвайпUP» с градиентом
                    _buildGradientTitle(
                      'СвайпUP',
                      mainGradient,
                    ),
                    const SizedBox(height: 40),

                    // Список преимуществ
                    _buildBenefitItem(
                      iconData: Icons.favorite_outline,
                      text:
                          'Общение без взаимных лайков и\nбезлимитный просмотр профилей',
                      gradient: mainGradient,
                    ),
                    const SizedBox(height: 16),
                    _buildBenefitItem(
                      iconData: Icons.star_outline,
                      text:
                          'Неограниченное «Избранное» и\nприоритетная выдача в ленте',
                      gradient: mainGradient,
                    ),
                    const SizedBox(height: 16),
                    _buildBenefitItem(
                      iconData: Icons.lock_outline,
                      text: 'Дополнительные настройки приватности',
                      gradient: mainGradient,
                    ),
                    const SizedBox(height: 16),
                    _buildBenefitItem(
                      iconData: Icons.no_photography_outlined,
                      text: 'Защита от скриншотов',
                      gradient: mainGradient,
                    ),
                    const SizedBox(height: 40),

                    // Кнопка «Подключить»
                    GradientButton(
                        textButton: 'Подключить',
                        gradientColors: const [
                          Color(0xFFF857A6),
                          Color(0xFF20BDFF),
                        ],
                        isGradientBorder: true, // градиентная обводка
                        onTap: () async {
                          try {
                            // 1) Вызываем метод активации на сервере
                            final result = await SubscriptionHttp()
                                .activatePromoSubscription();

                            // 2) Допустим, если всё ок — показываем экран успеха
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const PromoSubscriptionSuccessScreen(),
                              ),
                            );
                          } catch (e) {
                            // 3) Обработка ошибки
                            print("Ошибка при активации промо-подписки: $e");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Ошибка при активации промо-подписки: $e')),
                            );
                          }
                        }),
                    const SizedBox(height: 24),

                    // Подпись об условиях
                    Text.rich(
                      TextSpan(
                        text: 'Подключая подписку вы принимаете ',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[800],
                            ),
                        children: [
                          TextSpan(
                            text: 'условия проведения акции',
                            style: const TextStyle(
                              color: Colors.blueAccent,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Заголовок «СвайпUP» с градиентной заливкой текста
  Widget _buildGradientTitle(String text, Gradient gradient) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        foreground: Paint()
          ..shader = gradient.createShader(
            const Rect.fromLTWH(0, 0, 300, 70),
          ),
      ),
      textAlign: TextAlign.center,
    );
  }

  /// Пункт преимущества (иконка + текст), иконка в том же градиенте
  Widget _buildBenefitItem({
    required IconData iconData,
    required String text,
    required Gradient gradient,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (Rect bounds) => gradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: Icon(iconData, size: 28),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              height: 1.4,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
