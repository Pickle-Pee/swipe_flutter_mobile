import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        
        title: const Text('О приложении'),
      ),
      body: Container(
        // Ширина на весь экран
        width: double.infinity,
        // Небольшие отступы от краёв
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        // Если нужно центрировать всё содержимое (и саму Column) по горизонтали,
        // можно использовать alignment:
        // alignment: Alignment.topCenter, // Тогда «прилипнет» к верху, но по центру по горизонтали

        child: Column(
          // Горизонтальное выравнивание детей в Column
          crossAxisAlignment: CrossAxisAlignment.center,
          // Вертикальное расположение: сверху вниз
          // Если хотите «прижать» контент к верхней части, оставьте start
          // mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Лого
            CircleAvatar(
              radius: 70,
              backgroundColor: Colors.transparent,
              child: SvgPicture.asset(
                'assets/svg/app_logo.svg',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),

            // Название
            Text(
              'СВАЙП',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),

            // Версия
            Text(
              'Версия 1.1.0\nСборка: 14',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 16,
                  ),
            ),
            const SizedBox(height: 16),

            // Контакты
            Text(
              'Контакты:',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Email: info@swipe-corp.ru\n'
              'Сайт: https://swipe-app.ru',
              textAlign: TextAlign.center,
            ),

            const Spacer(), // "Выталкиваем" копирайт к нижней части экрана

            // Копирайт (жирным)
            Text(
              '© 2023 - 2024, ООО "СВАЙП"',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
