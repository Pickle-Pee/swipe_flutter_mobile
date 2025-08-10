import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:swiper/config.dart';
import 'package:swiper/widgets/bunner.dart';
import 'dart:convert';
import '../repositories/banner/bunner_repo.dart';

class GeoLocationScreen extends StatefulWidget {
  const GeoLocationScreen({super.key});

  @override
  _GeoLocationScreenState createState() => _GeoLocationScreenState();
}

class _GeoLocationScreenState extends State<GeoLocationScreen> {
  @override
  void initState() {
    super.initState();
    _initGeolocation();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      bunnerRepo.myStream.listen((event) {
        if (event == "view") {
          showModalBottomSheet(
            isDismissible: false,
            barrierColor: Colors.transparent,
            isScrollControlled: true,
            backgroundColor: Colors.white,
            context: context,
            useSafeArea: true,
            builder: (context) {
              return GestureDetector(
                  onVerticalDragDown: (_) {}, child: const Bunner());
            },
          );
        }
      });
    });
  }

  void _initGeolocation() {
    _requestGeolocationAndSend();
  }

  Future<void> _requestGeolocationAndSend() async {
    try {
      Position position = await _determinePosition();
      String accessToken =
          'your_access_token_here'; // Замените на реальный токен
      await _sendGeolocation(position, accessToken);
    } catch (e) {
      print('Ошибка при запросе геолокации или отправке данных: $e');
      // Здесь можно обработать ошибки, например, показать уведомление пользователю
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Проверка, включен ли сервис геолокации
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Сервис не включен, нельзя продолжить
      return Future.error('Сервис геолокации отключен');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Пользователь отклонил разрешение
        return Future.error('Разрешение на использование геолокации отклонено');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Пользователь отклонил разрешение навсегда
      return Future.error(
          'Разрешение на использование геолокации отклонено навсегда');
    }

    // Получение текущей позиции пользователя
    return await Geolocator.getCurrentPosition();
  }

  Future<void> _sendGeolocation(Position position, String accessToken) async {
    final url = Uri.parse('${AppConfig.baseAppUrl}/add_geolocation');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({
        'latitude': position.latitude,
        'longitude': position.longitude,
      }),
    );

    if (response.statusCode == 200) {
      // Успешная отправка
      print('Геолокация успешно отправлена');
    } else {
      // Обработка ошибки
      print('Ошибка отправки геолокации: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Геолокация пользователя'),
      ),
      body: const Center(
        child: Text('Геолокация обрабатывается...'),
      ),
    );
  }
}
