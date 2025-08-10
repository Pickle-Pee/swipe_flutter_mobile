import 'package:flutter/material.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/models/attributes_response_user.dart';
import 'package:swiper/models/enums.dart';
import 'package:swiper/pages/interest/interest.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';

class AttributesScreen extends StatefulWidget {
  const AttributesScreen({super.key});

  @override
  State<AttributesScreen> createState() => _AttributesScreenState();
}

class _AttributesScreenState extends State<AttributesScreen> {
  final _formKey = GlobalKey<FormState>();

  int? height;
  SmokingAttitudeEnum? smokingAttitude;
  AlcoholAttitudeEnum? alcoholAttitude;
  ChildrenEnum? childrenPreference;
  WhatLookingForEnum? whatLookingFor;
  AppearanceEnum? appearance;
  ReligionEnum? religion;

  bool isLoading = false;

  void _submitAttributes() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        isLoading = true;
      });

      AttributesResponseUser attributes = AttributesResponseUser(
        height: height,
        smokingAttitude: smokingAttitude,
        alcoholAttitude: alcoholAttitude,
        childrenPreference: childrenPreference,
        whatLookingFor: whatLookingFor,
        appearance: appearance,
        religion: religion,
      );

      int result = await UserHttp().addUserAttributes(attributes);

      setState(() {
        isLoading = false;
      });

      if (result == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Атрибуты успешно обновлены')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => InterestPage(
              initialList: [],
              inProfile: false,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка при обновлении атрибутов')),
        );
      }
    }
  }

  Widget _buildTitleSection(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      children: [
        SizedBox(height: screenHeight * 0.05),
        const Text(
          "Отлично! Осталось немного",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w400,
            color: Color.fromRGBO(31, 41, 55, 1),
          ),
        ),
        SizedBox(height: screenHeight * 0.02),
        const Text(
          "Укажите свои атрибуты, чтобы сделать профиль более интересным",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Color.fromRGBO(31, 41, 55, 1),
          ),
        )
      ],
    );
  }

  InputDecoration _buildInputDecoration(String label,
      {bool isDropdown = false}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: Color.fromRGBO(31, 41, 55, 1),
      ),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.blue),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTitleSection(context),
                      const SizedBox(height: 30),

                      // Рост (необязательное поле)
                      TextFormField(
                        decoration: _buildInputDecoration('Рост (см)'),
                        keyboardType: TextInputType.number,
                        onSaved: (value) {
                          height = (value != null && value.isNotEmpty)
                              ? int.tryParse(value)
                              : null;
                        },
                        // Нет validator, значит поле необязательное
                      ),
                      const SizedBox(height: 16.0),

                      // Отношение к курению (необязательное)
                      DropdownButtonFormField<SmokingAttitudeEnum>(
                        decoration: _buildInputDecoration('Отношение к курению',
                            isDropdown: true),
                        items: SmokingAttitudeEnum.values.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          smokingAttitude = newValue;
                        },
                        value: smokingAttitude,
                        // Нет validator
                      ),
                      const SizedBox(height: 16.0),

                      // Отношение к алкоголю (необязательное)
                      DropdownButtonFormField<AlcoholAttitudeEnum>(
                        decoration: _buildInputDecoration(
                            'Отношение к алкоголю',
                            isDropdown: true),
                        items: AlcoholAttitudeEnum.values.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          alcoholAttitude = newValue;
                        },
                        value: alcoholAttitude,
                        // Нет validator
                      ),
                      const SizedBox(height: 16.0),

                      // Предпочтение относительно детей (необязательное)
                      DropdownButtonFormField<ChildrenEnum>(
                        decoration: _buildInputDecoration(
                            'Предпочтение относительно детей',
                            isDropdown: true),
                        items: ChildrenEnum.values.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          childrenPreference = newValue;
                        },
                        value: childrenPreference,
                        // Нет validator
                      ),
                      const SizedBox(height: 16.0),

                      // Цель использования приложения (необязательное)
                      DropdownButtonFormField<WhatLookingForEnum>(
                        decoration: _buildInputDecoration(
                            'Цель использования приложения',
                            isDropdown: true),
                        items: WhatLookingForEnum.values.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          whatLookingFor = newValue;
                        },
                        value: whatLookingFor,
                        // Нет validator
                      ),
                      const SizedBox(height: 16.0),

                      // Описание внешности (необязательное)
                      DropdownButtonFormField<AppearanceEnum>(
                        decoration: _buildInputDecoration('Описание внешности',
                            isDropdown: true),
                        items: AppearanceEnum.values.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          appearance = newValue;
                        },
                        value: appearance,
                        // Нет validator
                      ),
                      const SizedBox(height: 16.0),

                      // Религиозные убеждения (необязательное)
                      DropdownButtonFormField<ReligionEnum>(
                        decoration: _buildInputDecoration(
                            'Религиозные убеждения',
                            isDropdown: true),
                        items: ReligionEnum.values.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          religion = newValue;
                        },
                        value: religion,
                        // Нет validator
                      ),
                      const SizedBox(height: 32.0),

                      // Кнопка сохранения
                      Center(
                        child: GestureDetector(
                          onTap: _submitAttributes,
                          child: const GradientButton(
                              textButton: "Сохранить атрибуты"),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
