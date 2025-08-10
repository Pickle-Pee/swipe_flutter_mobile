import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/user/user_http.dart';

class LocationPermissionScreen extends StatelessWidget {
  final Function onPermissionGranted;

  const LocationPermissionScreen({Key? key, required this.onPermissionGranted})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Использовать\nместоположение?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Разрешите доступ к использованию геолокации в фоновом режиме для того, чтобы наши алгоритмы могли подобрать вам подходящую пару, а так всегда отображать актуальные рекомендации.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 40),
              const Icon(
                Icons.location_on,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 40),
              GestureDetector(
                onTap: () async {
                  bool serviceEnabled =
                      await Geolocator.isLocationServiceEnabled();
                  if (!serviceEnabled) {
                    // Если служба геолокации отключена, переходим на основной экран
                    onPermissionGranted();
                    Navigator.of(context).pop();
                    return;
                  }

                  var permission = await Geolocator.checkPermission();
                  if (permission == LocationPermission.denied) {
                    permission = await Geolocator.requestPermission();
                    if (permission == LocationPermission.denied) {
                      // Если разрешение на геолокацию не предоставлено, переходим на основной экран
                      onPermissionGranted();
                      Navigator.of(context).pop();
                      return;
                    }
                  }

                  final coor = await Geolocator.getCurrentPosition();
                  UserHttp().setUserGeo(coor.latitude, coor.longitude);

                  // Сохраняем, что пользователь уже видел запрос на геолокацию
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  await prefs.setBool('hasSeenGeoRequest', true);

                  // Переход на основной экран после успешного получения геолокации
                  onPermissionGranted();
                  Navigator.of(context).pop();
                },
                child: const GradientButton(textButton: "Хорошо"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
