// lib/pages/scene_photo.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/photo_http/photo_http.dart';
import 'package:swiper/widgets/profile_photo_widget.dart';
import 'dart:typed_data';

class ScenePhoto extends StatefulWidget {
  final Function(Uint8List, String) nextPage;

  const ScenePhoto({super.key, required this.nextPage});

  @override
  State<ScenePhoto> createState() => _ScenePhotoState();
}

class _ScenePhotoState extends State<ScenePhoto> {
  Uint8List? currentPhoto;
  String mimetype = "";

  Future<void> getPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (image != null) {
      Uint8List bytes = await image.readAsBytes();
      setState(() {
        currentPhoto = bytes;
        List<String> pathNameImage = image.name.split(".");
        mimetype = pathNameImage.last;
      });
    }
  }

  bool isPhotoLoad = false;
  int total = 1;
  int progress = 0;

  Future<void> uploadPhoto() async {
    if (isPhotoLoad || currentPhoto == null) {
      return;
    }
    setState(() {
      isPhotoLoad = true;
    });

    try {
      // Используем фиксированное имя файла
      String fixedFilename = 'profile_photo.$mimetype';

      FormData formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          currentPhoto!,
          filename: fixedFilename,
        ),
      });

      int code = await PhotoHttp().uploadUserPhoto(
        formData,
        true,
        (int totalBytes, int progressBytes) {
          setState(() {
            total = totalBytes;
            progress = progressBytes;
          });
        },
        1.0,
        0.0,
        0.0,
      );

      if (code == 0) {
        widget.nextPage(currentPhoto!, mimetype);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Ошибка при загрузке фото")),
        );
      }
    } catch (e) {
      print("Ошибка при загрузке фото: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Произошла ошибка: $e")),
      );
    } finally {
      setState(() {
        isPhotoLoad = false;
      });
    }
  }

  Future<void> _confirmChangePhoto() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Изменить фото"),
        content: const Text("Вы уверены, что хотите изменить ваше фото?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Отмена"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Изменить"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      getPhoto();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Получаем ширину экрана
    double screenWidth = MediaQuery.of(context).size.width;
    // Вычисляем 90% от ширины экрана
    double photoWidth = screenWidth * 0.9;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Располагаем элементы с пространством между ними
          children: [
            Expanded(
              child: currentPhoto == null
                  ? const Center(
                      child: Text(
                        "Выберите фото, которое будет вашим аватаром.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          color: Color.fromRGBO(31, 41, 55, 1),
                        ),
                      ),
                    )
                  : Center(
                      child: Stack(
                        children: [
                          ProfilePhotoWidget(
                            imageBytes: currentPhoto,
                            height: 400, // Оставляем текущую высоту
                            width: photoWidth, // Устанавливаем 90% ширины экрана
                            fit: BoxFit.cover,
                            onTap: () {
                              // Действие при нажатии на фото (например, просмотр в полноэкранном режиме)
                            },
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: GestureDetector(
                              onTap: _confirmChangePhoto,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GestureDetector(
                onTap: isPhotoLoad
                    ? null
                    : (currentPhoto == null ? getPhoto : uploadPhoto),
                child: GradientButton(
                  textButton: currentPhoto == null
                      ? 'Выбрать фото'
                      : isPhotoLoad
                          ? 'Подождите...'
                          : 'Продолжить',
                ),
              ),
            ),
            if (currentPhoto != null && isPhotoLoad)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: LinearProgressIndicator(
                  value: total != 0 ? progress / total : 0,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
