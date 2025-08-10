import 'package:flutter/material.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/user/user_http.dart';

class CityUpdate extends StatefulWidget {
  final String city;
  final Function(String) updateCity;
  const CityUpdate({required this.city, required this.updateCity, super.key});

  @override
  State<CityUpdate> createState() => _CityUpdateState();
}

class _CityUpdateState extends State<CityUpdate> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    _cityController.text = widget.city;
    citiValue = widget.city;
    super.initState();
  }

  List<String> cities = [];
  String citiValue = "";
  void getCities() async {
    if (_cityController.text.isEmpty) {
      cities = [];
      return;
    }
    final list = await UserHttp().getCities(_cityController.text);
    setState(() {
      cities = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.white,
      ),
      body: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 53, vertical: 100),
          child: Stack(
            children: [
              Column(
                children: [
                  TextField(
                    scrollPadding: const EdgeInsets.only(bottom: 90),
                    onChanged: (value) {
                      getCities();
                    },
                    controller: _cityController,
                    maxLength: 30,
                    decoration: const InputDecoration(
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        hintText: "Например: Москва",
                        counter: SizedBox.shrink()),
                  ),
                  Container(
                    height: 13,
                    alignment: Alignment.centerLeft,
                    child: const Text(
                      "",
                      style: TextStyle(fontSize: 10, color: Colors.red),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  const SizedBox(
                    height: 27,
                  ),
                  GestureDetector(
                      onTap: () {
                        widget.updateCity(citiValue);
                        Navigator.pop(context);
                      },
                      child: const GradientButton(textButton: "Продолжить")),
                  const SizedBox(
                    height: 40,
                  ),
                ],
              ),
              cities.isNotEmpty
                  ? Positioned(
                      top: 50,
                      child: Container(
                        height: 140,
                        decoration: const BoxDecoration(color: Colors.white),
                        width: MediaQuery.of(context).size.width - 106,
                        child: ListView.builder(
                          itemCount: cities.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  citiValue = cities[index];
                                  _cityController.text = citiValue;
                                  cities = [];
                                });
                              },
                              child: Container(
                                height: 40,
                                alignment: Alignment.centerLeft,
                                decoration: const BoxDecoration(
                                    border: Border(
                                        bottom: BorderSide(
                                            color: Color.fromARGB(
                                                255, 233, 230, 230)))),
                                child: Text(cities[index]),
                              ),
                            );
                          },
                        ),
                      ),
                    )
                  : const SizedBox.shrink()
            ],
          )),
    );
  }
}
