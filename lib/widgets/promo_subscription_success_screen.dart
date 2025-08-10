import 'package:flutter/material.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';

/// Небольшой виджет для градиентного текста
class GradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;

  const GradientText({
    Key? key,
    required this.text,
    required this.style,
    required this.gradient,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        style: style,
      ),
    );
  }
}

class PromoSubscriptionSuccessScreen extends StatelessWidget {
  const PromoSubscriptionSuccessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Тот же градиент, что и на PromoBannerScreen
    final Gradient mainGradient = const LinearGradient(
      colors: <Color>[
        Color(0xFFF857A6), // розовый
        Color(0xFF20BDFF), // голубой
      ],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );

    return Scaffold(
      // Фон с тем же баннером, что и PromoBannerScreen
      body: Stack(
        children: [
          // -- Фоновое изображение --
          Positioned.fill(
            child: Image.asset(
              'assets/images/promo_background.png',
              fit: BoxFit.cover,
            ),
          ),

          // -- Основной контент --
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/celebration_sticker.png',
                    width: 180,
                    height: 180,
                  ),
                  const SizedBox(height: 32),

                  // Заголовок
                  const Text(
                    'Промо-подписка активирована!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Описание, где "СвайпUP" делаем градиентным
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                      children: [
                        const TextSpan(
                          text: 'Теперь доступны все преимущества ',
                        ),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: GradientText(
                            text: 'СвайпUP',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            gradient: mainGradient,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Кнопка на ~70% ширины экрана
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: GradientButton(
                      textButton: 'Вперёд',
                      gradientColors: const [
                        Color(0xFFF857A6),
                        Color(0xFF20BDFF),
                      ],
                      isGradientBorder: true,
                      onTap: () {
                        // Закрываем все экраны и переходим на главный /tab
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/tab',
                          (route) => false,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
