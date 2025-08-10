import 'package:flutter/material.dart';

class GradientButton extends StatelessWidget {
  final String? textButton;
  final Widget? child;
  final VoidCallback? onTap;
  final bool isGradientBorder;
  final double height;
  final BorderRadius borderRadius;
  final List<Color> gradientColors;
  final Color backgroundColor;
  final double borderWidth;
  final TextStyle? textStyle;

  const GradientButton({
    Key? key,
    this.textButton,
    this.child,
    this.onTap,
    this.isGradientBorder = true, // По умолчанию градиентная заливка
    this.height = 43.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(20.0)),
    this.gradientColors = const [
      Color.fromRGBO(248, 87, 166, 1),
      Color.fromRGBO(32, 189, 255, 1),
    ],
    this.backgroundColor = Colors.white,
    this.borderWidth = 1.0,
    this.textStyle,
  })  : assert(child != null || textButton != null,
            'Either child or textButton must be provided.'),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    // Определяем содержимое кнопки
    Widget content = child ??
        Text(
          textButton!,
          style: textStyle ??
              const TextStyle(
                color: Colors.black, // Цвет текста по умолчанию
                fontSize: 18, // Размер текста
                fontWeight: FontWeight.w400,
              ),
        );

    // Выбор типа кнопки
    if (isGradientBorder) {
      // Кнопка с градиентной рамкой
      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: borderRadius,
          ),
          padding: EdgeInsets.all(borderWidth), // Толщина границы
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor, // Цвет фона внутри кнопки
              borderRadius: BorderRadius.circular(
                borderRadius.topLeft.x - borderWidth,
              ),
            ),
            alignment: Alignment.center,
            child: content,
          ),
        ),
      );
    } else {
      // Кнопка с градиентной заливкой
      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: borderRadius,
          ),
          alignment: Alignment.center,
          child: content,
        ),
      );
    }
  }
}
