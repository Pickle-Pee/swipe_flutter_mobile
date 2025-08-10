// scene_code.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/pages/auth/reg_page/reg_page.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/loader/loader.dart';
import 'package:swiper/repositories/reg_repo/reg_repo.dart';

class SceneCode extends StatefulWidget {
  final Function() nextStep;
  const SceneCode({super.key, required this.nextStep});

  @override
  State<SceneCode> createState() => _SceneCodeState();
}

class _SceneCodeState extends State<SceneCode> implements RegistrationSceneWidgets {
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  
  bool isCodeError = false;
  String errorCodeText = "";
  bool isLoad = false;
  
  int seconds = 30;
  late Timer timer;

  @override
  void initState() {
    super.initState();
    _codeFocusNode.requestFocus();
    startTimer();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocusNode.dispose();
    timer.cancel();
    super.dispose();
  }

  void startTimer() {
    setState(() {
      seconds = 30;
    });
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (seconds == 0) {
        timer.cancel();
      } else {
        setState(() {
          seconds--;
        });
      }
    });
  }

  resendCode() async {
    int code = await UserHttp().sendOTP(regRepo.number);
    if (code == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Код отправлен повторно")),
      );
      startTimer();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ошибка при отправке кода")),
      );
    }
  }

  void validate() async {
    if (isLoad) {
      return;
    }
    if (_codeController.text.length < 6) {
      setState(() {
        isCodeError = true;
        errorCodeText = "Длина кода 6 символов.";
      });
      return;
    }

    if (_codeController.text.length == 6) {
      setState(() {
        isLoad = true;
      });

      int code = await UserHttp().checkOTP(regRepo.number, _codeController.text);
      if (code != 0) {
        setState(() {
          isCodeError = true;
          errorCodeText = "Неверный код";
          isLoad = false;
        });
      } else {
        final dataReg = regRepo.generateJSON();
        int registrationCode = await UserHttp().registration(dataReg);
        if (registrationCode == 0) {
          // После успешной регистрации не переходим сразу на InterestPage,
          // а возвращаемся на MainLoader, который решит куда отправить пользователя.
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MainLoader()),
            (route) => false,
          );
        } else {
          setState(() {
            isCodeError = true;
            errorCodeText = "Ошибка при регистрации";
            isLoad = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [text(), body()],
    );
  }

  @override
  Widget body() {
    String secondsString = seconds < 10 ? "00:0$seconds" : "00:$seconds";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 53),
      child: Column(
        children: [
          TextField(
            focusNode: _codeFocusNode,
            scrollPadding: const EdgeInsets.only(bottom: 90),
            onChanged: (value) {
              setState(() {
                errorCodeText = "";
                isCodeError = false;
              });
            },
            controller: _codeController,
            maxLength: 6,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isCodeError ? Colors.red : Colors.blue,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isCodeError ? Colors.red : Colors.blue,
                ),
              ),
              hintText: "Код из смс (6 символов)",
              counter: const SizedBox.shrink(),
            ),
          ),
          Container(
            height: 13,
            alignment: Alignment.centerLeft,
            child: Text(
              errorCodeText,
              style: const TextStyle(fontSize: 10, color: Colors.red),
              textAlign: TextAlign.start,
            ),
          ),
          const SizedBox(height: 27),
          seconds != 0
              ? Text(
                  secondsString,
                  style: const TextStyle(color: Colors.blue),
                )
              : InkWell(
                  onTap: () {
                    resendCode();
                  },
                  child: const Text(
                    "Отправить код повторно",
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
          const SizedBox(height: 10),
          isLoad
              ? const CircularProgressIndicator()
              : GestureDetector(
                  onTap: validate,
                  child: const GradientButton(textButton: "Продолжить"),
                ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  @override
  Widget text() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      child: const Column(
        children: [
          SizedBox(height: 105),
          Text(
            "Добавление номера телефона",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w400,
              color: Color.fromRGBO(31, 41, 55, 1),
            ),
          ),
          SizedBox(height: 25),
          Text(
            "",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color.fromRGBO(31, 41, 55, 1),
            ),
          )
        ],
      ),
    );
  }
}
