import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_masked_text2/flutter_masked_text2.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/loader/loader.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final MaskedTextController _numberController =
      MaskedTextController(mask: '+7(000) 000-00-00');
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _focusNodeNumber = FocusNode();
  final FocusNode _focusNodeCode = FocusNode();

  bool isNumberError = false;
  String errorNumberText = "";
  bool isLoad = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _numberController.dispose();
    _codeController.dispose();
    _focusNodeNumber.dispose();
    _focusNodeCode.dispose();
    timer?.cancel();
    super.dispose();
  }

  int seconds = 30;
  Timer? timer;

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

  String page = "number";

  void numberValidation() async {
    if (_numberController.text.replaceAll(RegExp(r"[(|)| |-]"), "").length !=
        12) {
      setState(() {
        isNumberError = true;
        errorNumberText = "Некорректно введен номер";
      });
      return;
    }

    setState(() {
      isLoad = true;
    });

    String number =
        _numberController.text.replaceAll(RegExp(r'[\s\-\+\(\)]+'), "");
    int resultValidation = await UserHttp().checkPhonForReg(number);

    if (resultValidation == 667) {
      setState(() {
        isNumberError = true;
        errorNumberText = "Номер телефона не зарегистрирован";
        isLoad = false;
      });
      return;
    } else if (resultValidation == 612) {
      int code = await UserHttp().sendOTP(number);
      if (code == 0) {
        _focusNodeNumber.unfocus();
        _focusNodeCode.requestFocus();
        setState(() {
          page = "code";
          isLoad = false;
        });
        startTimer();
      } else {
        setState(() {
          isNumberError = true;
          errorNumberText = "Ошибка при отправке кода";
          isLoad = false;
        });
      }
      return;
    } else if (resultValidation == -1) {
      setState(() {
        isNumberError = true;
        errorNumberText = "Произошла ошибка. Попробуйте позже.";
        isLoad = false;
      });
      return;
    }
  }

  void codeValidation() async {
    if (_codeController.text.length == 6) {
      setState(() {
        isLoad = true;
      });

      int code = await UserHttp().login(
          _numberController.text.replaceAll(RegExp(r'[\s\-\+\(\)]+'), ""),
          _codeController.text);
      if (code == 0) {
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const MainLoader(),
            ),
            (route) => false);
      } else {
        setState(() {
          isNumberError = true;
          errorNumberText = "Неверный код";
          isLoad = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.white,
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 53),
        height: MediaQuery.of(context).size.height,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(0),
          child: SafeArea(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const SizedBox(
                    height: 150,
                  ),
                  SvgPicture.asset("assets/svg/app_logo.svg"),
                  const SizedBox(
                    height: 20,
                  ),
                  const Text(
                    "СВАЙП",
                    style: TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.w400,
                        color: Colors.black),
                  ),
                  const SizedBox(
                    height: 154,
                  ),
                  page == "number" ? _numberView() : _codeView()
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberView() {
    return Column(
      children: [
        TextField(
          keyboardType: TextInputType.phone,
          scrollPadding: const EdgeInsets.only(bottom: 90),
          focusNode: _focusNodeNumber,
          onChanged: (value) {
            setState(() {
              errorNumberText = "";
              isNumberError = false;
            });
          },
          controller: _numberController,
          decoration: InputDecoration(
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide:
                    BorderSide(color: isNumberError ? Colors.red : Colors.blue),
              ),
              hintText: "Телефон"),
        ),
        Container(
          height: 13,
          alignment: Alignment.centerLeft,
          child: Text(
            errorNumberText,
            style: const TextStyle(fontSize: 10, color: Colors.red),
            textAlign: TextAlign.start,
          ),
        ),
        const SizedBox(
          height: 27,
        ),
        GestureDetector(
            onTap: numberValidation,
            child: GradientButton(
                textButton: isLoad ? "Подождите..." : "Продолжить")),
        const SizedBox(
          height: 40,
        ),
      ],
    );
  }

  Widget _codeView() {
    String secondsString = seconds < 10 ? "00:0$seconds" : "00:$seconds";
    return Column(
      children: [
        TextField(
          keyboardType: TextInputType.number,
          scrollPadding: const EdgeInsets.only(bottom: 150),
          focusNode: _focusNodeCode,
          onChanged: (value) {
            setState(() {
              errorNumberText = "";
              isNumberError = false;
              if (value.length == 6) {
                codeValidation(); // Проверка кода после ввода 6 символов
              }
            });
          },
          controller: _codeController,
          maxLength: 6,
          decoration: InputDecoration(
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide:
                    BorderSide(color: isNumberError ? Colors.red : Colors.blue),
              ),
              hintText: "Код из смс (6 символов)",
              counter: const SizedBox.shrink()),
        ),
        Container(
          height: 13,
          alignment: Alignment.centerLeft,
          child: Text(
            errorNumberText,
            style: const TextStyle(fontSize: 10, color: Colors.red),
            textAlign: TextAlign.start,
          ),
        ),
        const SizedBox(
          height: 27,
        ),
        seconds != 0
            ? Text(
                secondsString,
                style: const TextStyle(color: Colors.blue),
              )
            : InkWell(
                onTap: () async {
                  await UserHttp().sendOTP(_numberController.text
                      .replaceAll(RegExp(r'[\s\-\+\(\)]+'), ""));
                  startTimer();
                },
                child: const Text(
                  "Отправить код повторно",
                  style: TextStyle(color: Colors.blue),
                ),
              ),
        const SizedBox(
          height: 10,
        ),
      ],
    );
  }
}
