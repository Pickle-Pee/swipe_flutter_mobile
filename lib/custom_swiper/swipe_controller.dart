import 'package:flutter/material.dart';

class SwipeController {
  Offset cardOffset = Offset.zero;
  double rotation = 0.0;

  void onPanUpdate(DragUpdateDetails details) {
    cardOffset += details.delta;
    rotation = cardOffset.dx / 300; // Обновление поворота карточки
  }

  void onPanEnd(DragEndDetails details, VoidCallback onSwipeEnd) {
    if (cardOffset.dx > 150) {
      // Свайп направо
      _animateSwipe(const Offset(2 * 300, 0), onSwipeEnd);
    } else if (cardOffset.dx < -150) {
      // Свайп налево
      _animateSwipe(const Offset(-2 * 300, 0), onSwipeEnd);
    } else {
      _resetPosition();
    }
  }

  void _animateSwipe(Offset endOffset, VoidCallback onSwipeEnd) {
    cardOffset = endOffset;
    onSwipeEnd();
  }

  void _resetPosition() {
    cardOffset = Offset.zero;
    rotation = 0.0;
  }

  void dispose() {
    // Освобождение ресурсов, если потребуется
  }
}
