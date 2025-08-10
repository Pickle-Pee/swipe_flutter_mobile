import 'package:flutter/material.dart';

// ignore: must_be_immutable
class GradientBorder extends StatelessWidget {
  final Widget child;
  final List<Color> colors;
  double? height = 0;
  EdgeInsets? padding;
  Color? backgroundColor;
  GradientBorder(
      {required this.child,
      required this.colors,
      this.height,
      this.padding,
      this.backgroundColor,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: Colors.transparent,
            width: 1.0,
          ),
        ),
        child: Container(
            alignment: Alignment.center,
            padding: padding,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(19.0),
            ),
            child: child));
  }
}
