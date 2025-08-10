// lib/camera_stub.dart
import 'package:swiper/camera_stub.dart';

/// Заглушка для пакета camera (используется в Web-сборке).

// Экспортируем точно тот же тип CameraDescription из camera_platform_interface,
// чтобы main.dart «видел» этот тип при условном импорте.
export 'package:camera_platform_interface/src/types/camera_description.dart'
    show CameraDescription;

/// В Web возвращаем пустой список CameraDescription, но сам тип совпадает
/// с тем, который использует плагин camera на мобильных.
Future<List<CameraDescription>> availableCameras() async {
  return <CameraDescription>[];
}
