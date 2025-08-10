import 'package:flutter/material.dart';

class InterestItemCircular extends StatelessWidget {
  final String textButton;
  final EdgeInsets padding;
  const InterestItemCircular(
      {required this.textButton, required this.padding, super.key});

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Container(
          margin: const EdgeInsets.only(right: 5, top: 5),
          height: 30,

          // width: textButton.length*10,
          constraints: const BoxConstraints(minWidth: 40),
          decoration: BoxDecoration(
            color: Colors.red,
            gradient: const LinearGradient(
              colors: [
                Color.fromRGBO(248, 87, 166, 1),
                Color.fromRGBO(32, 189, 255, 1)
              ],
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
              color: Colors.white,
              borderRadius: BorderRadius.circular(19.0),
            ),
            child: Text(
              textButton,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          )),
    );
  }
}
