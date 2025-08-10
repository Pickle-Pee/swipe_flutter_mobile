import 'package:flutter/material.dart';
import 'package:flutter_masked_text2/flutter_masked_text2.dart';
import 'package:intl/intl.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/auth/reg_page/reg_page.dart';
import 'package:swiper/repositories/reg_repo/reg_repo.dart';

class SceneNumber extends StatefulWidget {
  final Function() nextStep;
  const SceneNumber({super.key, required this.nextStep});

  @override
  State<SceneNumber> createState() => _SceneNumberState();
}

class _SceneNumberState extends State<SceneNumber>
    implements RegistrationSceneWidgets {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [text(), body()],
    );
  }

  final MaskedTextController _numberController =
      MaskedTextController(mask: '+7(000) 000-00-00');
  bool isNumberError = false;
  String errorNumberText = "";
  bool isLoad = false;
  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  String formattedDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void validate() async {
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
      // Если номер не зарегистрирован, отправляем OTP и переходим на следующий шаг
      int code = await UserHttp().sendOTP(number);
      if (code == 0) {
        widget.nextStep();
        regRepo.updateNumber(number);
      } else {
        setState(() {
          isNumberError = true;
          errorNumberText = "Ошибка при отправке кода";
          isLoad = false;
        });
      }
    } else if (resultValidation == 612) {
      setState(() {
        isNumberError = true;
        errorNumberText = "Данный телефон уже зарегистрирован";
        isLoad = false;
      });
    } else if (resultValidation == -1) {
      setState(() {
        isNumberError = true;
        errorNumberText = "Произошла ошибка. Попробуйте позже.";
        isLoad = false;
      });
    }
  }

  @override
  Widget body() {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 53),
        child: Column(
          children: [
            TextField(
              keyboardType: TextInputType.number,
              scrollPadding: const EdgeInsets.only(bottom: 90),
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
                    borderSide: BorderSide(
                        color: isNumberError ? Colors.red : Colors.blue),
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
                onTap: validate,
                child: const GradientButton(textButton: "Продолжить")),
            const SizedBox(
              height: 40,
            ),
          ],
        ));
  }

  @override
  Widget text() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      child: const Column(
        children: [
          SizedBox(
            height: 105,
          ),
          Text(
            "Добавление номера телефона",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w400,
                color: Color.fromRGBO(31, 41, 55, 1)),
          ),
          SizedBox(
            height: 25,
          ),
          Text(
            "",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color.fromRGBO(31, 41, 55, 1)),
          )
        ],
      ),
    );
  }
}
