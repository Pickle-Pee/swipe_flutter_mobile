// lib/pages/verification_success_scene.dart
import 'package:flutter/material.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';

class VerificationSuccessScene extends StatelessWidget {
  final VoidCallback onContinue;

  const VerificationSuccessScene({Key? key, required this.onContinue})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 32),
            const Text(
              'Ура! Вы прошли верификацию!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Мы смогли вас верифицировать и теперь у вас есть полный доступ к приложению. Приятных знакомств!\nПерезапустите приложение, чтобы изменения вступили в силу!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 250,
            ),
            const Spacer(),
            GradientButton(
              onTap: onContinue,
              textButton: 'К знакомствам',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
