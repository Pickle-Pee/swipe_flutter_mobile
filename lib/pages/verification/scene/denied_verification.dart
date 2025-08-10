import 'package:flutter/material.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';

class VerificationFailedScene extends StatelessWidget {
  final VoidCallback onRetry;

  const VerificationFailedScene({Key? key, required this.onRetry})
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
              'Упс! Кажется, вы не прошли верификацию!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Мы не смогли вас верифицировать. Кажется, нужно попробовать еще раз.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.cancel,
              color: Colors.red,
              size: 250,
            ),
            const Spacer(),
            GestureDetector(
              onTap: onRetry,
              child: const GradientButton(
                textButton: 'Пройти повторно',
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
