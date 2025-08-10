import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/repositories/reg_repo/reg_repo.dart';

abstract class RegistrationSceneWidgets {
  Widget text();
  Widget body();
}

class ScenePersonalInfo extends StatefulWidget {
  final Function() nextStep;
  const ScenePersonalInfo({super.key, required this.nextStep});

  @override
  State<ScenePersonalInfo> createState() => _ScenePersonalInfoState();
}

class _ScenePersonalInfoState extends State<ScenePersonalInfo>
    implements RegistrationSceneWidgets {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _surnameFocusNode = FocusNode();
  final FocusNode _cityFocusNode = FocusNode();

  bool nameError = false;
  String messageNameError = "";
  bool surnameError = false;
  String messageSurnameError = "";
  bool isErrorGender = false;
  String messageGenderError = "";
  bool isErrorDate = false;
  String messageDateError = "";
  bool isErrorCity = false;
  String messageCityError = "";

  int variableGender = -1;
  DateTime? date;
  String citiValue = "";
  List<String> cities = [];

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _cityController.dispose();
    _nameFocusNode.dispose();
    _surnameFocusNode.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  // Форматирование даты
  String formattedDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Получение списка городов
  void getCities() async {
    if (_cityController.text.isEmpty) {
      setState(() {
        cities = [];
      });
      return;
    }
    final list = await UserHttp().getCities(_cityController.text);
    setState(() {
      cities = list;
    });
  }

  // Валидация всех полей
  void validate() {
    bool isValid = true;

    // Валидация имени
    if (_nameController.text.trim().length < 2) {
      setState(() {
        nameError = true;
        messageNameError = "Длина имени должна быть больше 1 символа";
      });
      isValid = false;
    }

    // Валидация фамилии
    if (_surnameController.text.trim().length < 2) {
      setState(() {
        surnameError = true;
        messageSurnameError = "Длина фамилии должна быть больше 1 символа";
      });
      isValid = false;
    }

    // Валидация пола
    if (variableGender == -1) {
      setState(() {
        isErrorGender = true;
        messageGenderError = "Укажите свой пол!";
      });
      isValid = false;
    }

    // Валидация даты рождения
    if (date == null) {
      setState(() {
        isErrorDate = true;
        messageDateError = "Укажите дату рождения";
      });
      isValid = false;
    }

    // Валидация города
    if (citiValue.isEmpty || _cityController.text.isEmpty) {
      setState(() {
        isErrorCity = true;
        messageCityError = "Выберите город!";
      });
      isValid = false;
    }

    // Если все поля валидны, сохраняем данные и переходим к следующему шагу
    if (isValid) {
      regRepo.updateName(_nameController.text.trim());
      regRepo.updateSurname(_surnameController.text.trim());

      if (variableGender == 0) {
        regRepo.updateGender("male");
      } else {
        regRepo.updateGender("female");
      }

      regRepo.birth = formattedDate(date!);
      regRepo.city = citiValue;

      _nameFocusNode.unfocus();
      _surnameFocusNode.unfocus();
      _cityFocusNode.unfocus();

      widget.nextStep();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Column(
            children: [
              text(),
              body(),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget text() {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    double topMargin = screenHeight * 0.05;
    double horizontalPadding = screenWidth * 0.07;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        children: [
          SizedBox(
            height: topMargin,
          ),
          Text(
            "Привет! Давай создадим твой профиль",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: screenHeight * 0.03,
                fontWeight: FontWeight.w400,
                color: const Color.fromRGBO(31, 41, 55, 1)),
          ),
          SizedBox(
            height: screenHeight * 0.02,
          ),
          Text(
            "Введите свои данные для создания аккаунта",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: screenHeight * 0.02,
                fontWeight: FontWeight.w400,
                color: const Color.fromRGBO(31, 41, 55, 1)),
          )
        ],
      ),
    );
  }

  @override
  Widget body() {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    double horizontalPadding = screenWidth * 0.1;
    double topMargin = screenHeight * 0.02;

    return Container(
      margin: EdgeInsets.only(top: topMargin),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Имя
          TextField(
            focusNode: _nameFocusNode,
            scrollPadding: EdgeInsets.only(bottom: screenHeight * 0.25),
            onChanged: (value) {
              setState(() {
                nameError = false;
                messageNameError = "";
              });
            },
            controller: _nameController,
            maxLength: 15,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[а-яёА-ЯЁA-z]')),
            ],
            decoration: InputDecoration(
                labelText: "Имя",
                enabledBorder: UnderlineInputBorder(
                  borderSide:
                      BorderSide(color: nameError ? Colors.red : Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide:
                      BorderSide(color: nameError ? Colors.red : Colors.blue),
                ),
                counter: const SizedBox.shrink()),
          ),
          if (nameError)
            Text(
              messageNameError,
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          SizedBox(height: screenHeight * 0.02),

          // Фамилия
          TextField(
            scrollPadding: EdgeInsets.only(bottom: screenHeight * 0.15),
            focusNode: _surnameFocusNode,
            onChanged: (value) {
              setState(() {
                surnameError = false;
                messageSurnameError = "";
              });
            },
            controller: _surnameController,
            maxLength: 15,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[а-яёА-ЯЁA-z]')),
            ],
            decoration: InputDecoration(
                labelText: "Фамилия",
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                      color: surnameError ? Colors.red : Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                      color: surnameError ? Colors.red : Colors.blue),
                ),
                counter: const SizedBox.shrink()),
          ),
          if (surnameError)
            Text(
              messageSurnameError,
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          SizedBox(height: screenHeight * 0.02),

          // Пол
          Text(
            "Пол",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            children: [
              Expanded(child: genderItem("Мужчина", 0)),
              SizedBox(width: screenWidth * 0.05),
              Expanded(child: genderItem("Женщина", 1)),
            ],
          ),
          if (isErrorGender)
            Text(
              messageGenderError,
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          SizedBox(height: screenHeight * 0.02),

          // Дата рождения
          Text(
            "Дата рождения",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: screenHeight * 0.01),
          GestureDetector(
            onTap: () async {
              DateTime? dateForPicker = await showDatePicker(
                  context: context,
                  firstDate: DateTime(1950),
                  lastDate: DateTime(DateTime.now().year - 18,
                      DateTime.now().month, DateTime.now().day),
                  initialDate: DateTime(1999));
              if (dateForPicker != null) {
                setState(() {
                  date = dateForPicker;
                  isErrorDate = false;
                  messageDateError = "";
                });
              }
            },
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                  color: isErrorDate
                      ? const Color.fromARGB(255, 214, 172, 169)
                      : const Color.fromARGB(255, 224, 223, 223),
                  borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  const Icon(Icons.calendar_month),
                  const SizedBox(width: 10),
                  Text(date != null ? formattedDate(date!) : "Выберите дату"),
                ],
              ),
            ),
          ),
          if (isErrorDate)
            Text(
              messageDateError,
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          SizedBox(height: screenHeight * 0.02),

          // Город
          TextField(
            focusNode: _cityFocusNode,
            scrollPadding: const EdgeInsets.only(bottom: 90),
            onChanged: (value) {
              getCities();
              setState(() {
                messageCityError = "";
                isErrorCity = false;
              });
            },
            controller: _cityController,
            maxLength: 30,
            decoration: InputDecoration(
                labelText: "Город",
                enabledBorder: UnderlineInputBorder(
                  borderSide:
                      BorderSide(color: isErrorCity ? Colors.red : Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide:
                      BorderSide(color: isErrorCity ? Colors.red : Colors.blue),
                ),
                counter: const SizedBox.shrink()),
          ),
          if (isErrorCity)
            Text(
              messageCityError,
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          SizedBox(height: screenHeight * 0.02),

          // Список городов
          if (cities.isNotEmpty)
            Container(
              height: 140,
              decoration: const BoxDecoration(color: Colors.white, boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                )
              ]),
              child: ListView.builder(
                itemCount: cities.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(cities[index]),
                    onTap: () {
                      setState(() {
                        citiValue = cities[index];
                        _cityController.text = citiValue;
                        cities = [];
                      });
                    },
                  );
                },
              ),
            ),

          SizedBox(height: screenHeight * 0.03),

          // Кнопка продолжить
          Center(
            child: GestureDetector(
                onTap: validate,
                child: const GradientButton(textButton: "Продолжить")),
          ),
        ],
      ),
    );
  }

  // Виджет выбора пола
  Widget genderItem(String text, int variable) {
    return GestureDetector(
      onTap: () {
        setState(() {
          variableGender = variable;
          isErrorGender = false;
          messageGenderError = "";
        });
      },
      child: Container(
        height: 45,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
                color: variableGender != variable
                    ? const Color.fromRGBO(31, 41, 55, 1)
                    : variable == 0
                        ? const Color.fromRGBO(0, 154, 218, 1)
                        : const Color.fromRGBO(230, 40, 133, 1))),
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Color.fromRGBO(31, 41, 55, 1)),
        ),
      ),
    );
  }
}
