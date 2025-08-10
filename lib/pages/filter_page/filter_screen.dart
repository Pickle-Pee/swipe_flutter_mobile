import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/models/enums.dart';
// Предполагается, что у вас уже подключены все необходимые enum-ы и их расширения.

class FilterScreen extends StatefulWidget {
  const FilterScreen({Key? key}) : super(key: key);

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _cityController = TextEditingController();
  final FocusNode _cityFocusNode = FocusNode();
  List<String> cities = [];
  String citiValue = "";

  int? minAge;
  int? maxAge;
  int? minHeight;
  int? maxHeight;

  SmokingAttitudeEnum? smokingAttitude;
  AlcoholAttitudeEnum? alcoholAttitude;
  ChildrenEnum? childrenPreference;
  WhatLookingForEnum? whatLookingFor;
  AppearanceEnum? appearance;
  ReligionEnum? religion;

  @override
  void initState() {
    super.initState();
    _loadFilters();
  }

  Future<void> _loadFilters() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      citiValue = prefs.getString("filter_city") ?? "";
      _cityController.text = citiValue;
      minAge = prefs.getInt("filter_minAge");
      maxAge = prefs.getInt("filter_maxAge");
      minHeight = prefs.getInt("filter_minHeight");
      maxHeight = prefs.getInt("filter_maxHeight");

      String? smokingValue = prefs.getString("filter_smokingAttitude");
      if (smokingValue != null) {
        smokingAttitude = SmokingAttitudeExtension.fromString(smokingValue);
      }

      String? alcoholValue = prefs.getString("filter_alcoholAttitude");
      if (alcoholValue != null) {
        alcoholAttitude = AlcoholAttitudeExtension.fromString(alcoholValue);
      }

      String? childrenValue = prefs.getString("filter_childrenPreference");
      if (childrenValue != null) {
        childrenPreference = ChildrenEnumExtension.fromString(childrenValue);
      }

      String? whatValue = prefs.getString("filter_whatLookingFor");
      if (whatValue != null) {
        whatLookingFor = WhatLookingForExtension.fromString(whatValue);
      }

      String? appearanceValue = prefs.getString("filter_appearance");
      if (appearanceValue != null) {
        appearance = AppearanceEnumExtension.fromString(appearanceValue);
      }

      String? religionValue = prefs.getString("filter_religion");
      if (religionValue != null) {
        religion = ReligionExtension.fromString(religionValue);
      }
    });
  }

  Future<void> _saveFilters(Map<String, dynamic> filters) async {
    final prefs = await SharedPreferences.getInstance();
    // Сохраняем строковые и числовые значения
    await prefs.setString("filter_city", filters["city"] ?? "");
    if (filters["minAge"] != null)
      await prefs.setInt("filter_minAge", filters["minAge"]);
    else
      await prefs.remove("filter_minAge");
    if (filters["maxAge"] != null)
      await prefs.setInt("filter_maxAge", filters["maxAge"]);
    else
      await prefs.remove("filter_maxAge");

    if (filters["minHeight"] != null)
      await prefs.setInt("filter_minHeight", filters["minHeight"]);
    else
      await prefs.remove("filter_minHeight");
    if (filters["maxHeight"] != null)
      await prefs.setInt("filter_maxHeight", filters["maxHeight"]);
    else
      await prefs.remove("filter_maxHeight");

    if (filters["smokingAttitude"] != null) {
      await prefs.setString(
          "filter_smokingAttitude", filters["smokingAttitude"]);
    } else {
      await prefs.remove("filter_smokingAttitude");
    }

    if (filters["alcoholAttitude"] != null) {
      await prefs.setString(
          "filter_alcoholAttitude", filters["alcoholAttitude"]);
    } else {
      await prefs.remove("filter_alcoholAttitude");
    }

    if (filters["childrenPreference"] != null) {
      await prefs.setString(
          "filter_childrenPreference", filters["childrenPreference"]);
    } else {
      await prefs.remove("filter_childrenPreference");
    }

    if (filters["whatLookingFor"] != null) {
      await prefs.setString("filter_whatLookingFor", filters["whatLookingFor"]);
    } else {
      await prefs.remove("filter_whatLookingFor");
    }

    if (filters["appearance"] != null) {
      await prefs.setString("filter_appearance", filters["appearance"]);
    } else {
      await prefs.remove("filter_appearance");
    }

    if (filters["religion"] != null) {
      await prefs.setString("filter_religion", filters["religion"]);
    } else {
      await prefs.remove("filter_religion");
    }
  }

  Future<void> _resetFilters() async {
    setState(() {
      citiValue = "";
      _cityController.clear();
      cities = [];
      minAge = null;
      maxAge = null;
      minHeight = null;
      maxHeight = null;
      smokingAttitude = null;
      alcoholAttitude = null;
      childrenPreference = null;
      whatLookingFor = null;
      appearance = null;
      religion = null;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Можно просто clear или remove конкретных ключей

    _formKey.currentState!.reset(); // Сброс формы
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

  void _applyFilter() async {
    final filters = {
      "city": citiValue.isNotEmpty ? citiValue : null,
      "minAge": minAge,
      "maxAge": maxAge,
      "minHeight": minHeight,
      "maxHeight": maxHeight,
      "smokingAttitude": smokingAttitude?.value,
      "alcoholAttitude": alcoholAttitude?.value,
      "childrenPreference": childrenPreference?.value,
      "whatLookingFor": whatLookingFor?.value,
      "appearance": appearance?.value,
      "religion": religion?.value,
    };

    // Сохраняем фильтры в SharedPreferences
    await _saveFilters(filters);

    Navigator.pop(context, filters);
  }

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

  @override
  void dispose() {
    _cityController.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Город
                TextFormField(
                  focusNode: _cityFocusNode,
                  controller: _cityController,
                  maxLength: 30,
                  decoration: _buildInputDecoration('Город'),
                  onChanged: (value) {
                    getCities();
                  },
                  onSaved: (value) {
                    citiValue = value?.trim() ?? "";
                  },
                ),
                if (cities.isNotEmpty)
                  Container(
                    height: 140,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        )
                      ],
                    ),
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
                const SizedBox(height: 16.0),

                // Диапазон возраста
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: _buildInputDecoration('Мин. возраст'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              int.tryParse(value) == null) {
                            return 'Введите число';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          minAge = (value != null && value.isNotEmpty)
                              ? int.tryParse(value)
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: TextFormField(
                        decoration: _buildInputDecoration('Макс. возраст'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              int.tryParse(value) == null) {
                            return 'Введите число';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          maxAge = (value != null && value.isNotEmpty)
                              ? int.tryParse(value)
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),

                // Диапазон роста
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: _buildInputDecoration('Мин. рост (см)'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              int.tryParse(value) == null) {
                            return 'Введите число';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          minHeight = (value != null && value.isNotEmpty)
                              ? int.tryParse(value)
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: TextFormField(
                        decoration: _buildInputDecoration('Макс. рост (см)'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              int.tryParse(value) == null) {
                            return 'Введите число';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          maxHeight = (value != null && value.isNotEmpty)
                              ? int.tryParse(value)
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),

                // Отношение к курению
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
                ),
                const SizedBox(height: 16.0),

                // Отношение к алкоголю
                DropdownButtonFormField<AlcoholAttitudeEnum>(
                  decoration: _buildInputDecoration('Отношение к алкоголю',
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
                ),
                const SizedBox(height: 16.0),

                // Отношение к детям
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
                ),
                const SizedBox(height: 16.0),

                // Цель использования приложения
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
                ),
                const SizedBox(height: 16.0),

                // Внешность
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
                ),
                const SizedBox(height: 16.0),

                // Религиозные убеждения
                DropdownButtonFormField<ReligionEnum>(
                  decoration: _buildInputDecoration('Религиозные убеждения',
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
                ),
                const SizedBox(height: 32.0),

                // Кнопка применить

                Center(
                  child: GestureDetector(
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        _applyFilter();
                      }
                    },
                    child: const GradientButton(textButton: "Применить фильтр"),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      _resetFilters();
                    },
                    child: const GradientButton(textButton: "Сбросить фильтры"),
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
