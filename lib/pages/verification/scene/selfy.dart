// lib/pages/scene_selfy.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/photo_http/photo_http.dart';
import 'package:swiper/widgets/profile_photo_widget.dart';
import 'dart:typed_data';

class SceneSelfy extends StatefulWidget {
  final Uint8List profilePhoto;
  final String profileMimetype;
  final Function(int) handleVerificationResult;

  const SceneSelfy({
    super.key,
    required this.profilePhoto,
    required this.profileMimetype,
    required this.handleVerificationResult,
  });

  @override
  State<SceneSelfy> createState() => _SceneSelfyState();
}

class _SceneSelfyState extends State<SceneSelfy> {
  Uint8List? currentSelfie;
  bool isPhotoLoad = false;
  String selfieMimetype = "";

  Future<void> takeSelfie() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        Uint8List bytes = await image.readAsBytes();
        setState(() {
          currentSelfie = bytes;
          List<String> pathNameImage = image.name.split(".");
          selfieMimetype = pathNameImage.last;
        });
        print("Селфи успешно сделано: mimetype = $selfieMimetype");
      } else {
        print("Селфи не было сделано.");
      }
    } catch (e) {
      print("Ошибка при захвате селфи: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка при захвате селфи: $e")),
      );
    }
  }

  Future<void> uploadPhoto() async {
    if (isPhotoLoad) {
      print("Загрузка уже идет, ждем завершения...");
      return;
    }
    if (currentSelfie == null || selfieMimetype.isEmpty) {
      print("Нет селфи для загрузки или неизвестен тип файла.");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Пожалуйста, сделайте селфи для продолжения.")),
      );
      return;
    }

    setState(() {
      isPhotoLoad = true;
    });

    try {
      // Логируем размеры и MIME-типы фото перед отправкой
      print("Размер фото профиля: ${widget.profilePhoto.length} байт");
      print("MIME-тип фото профиля: ${widget.profileMimetype}");
      print("Размер селфи: ${currentSelfie!.length} байт");
      print("MIME-тип селфи: $selfieMimetype");

      FormData formData = FormData.fromMap({
        'profile_photo': MultipartFile.fromBytes(
          widget.profilePhoto,
          filename: 'profile_photo.${widget.profileMimetype}',
        ),
        'verification_selfie': MultipartFile.fromBytes(
          currentSelfie!,
          filename: 'selfie.$selfieMimetype',
        ),
      });

      print("Начинаем загрузку верификационных фото...");
      int code = await PhotoHttp().uploadVerifyPhoto(formData);

      // Логируем код ответа от сервера
      print("Код ответа от сервера: $code");

      // Если код ответа 0, значит верификация прошла успешно
      if (code == 0) {
        widget.handleVerificationResult(200); // Успех
      } else {
        widget.handleVerificationResult(403); // Отказ
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Верификация не прошла. Пожалуйста, попробуйте снова.")),
        );
      }
    } catch (e) {
      print("Ошибка при загрузке фото: $e");
      widget.handleVerificationResult(403);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка при загрузке фото: $e")),
      );
    } finally {
      setState(() {
        isPhotoLoad = false;
      });
    }
  }

  Future<void> _confirmRetakeSelfie() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Сделать селфи заново"),
        content: const Text("Вы уверены, что хотите сделать селфи заново?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Отмена"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Сделать заново"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      takeSelfie();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Получаем ширину экрана
    double screenWidth = MediaQuery.of(context).size.width;
    // Вычисляем 90% от ширины экрана
    double selfieWidth = screenWidth * 0.9;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Располагаем элементы с пространством между ними
          children: [
            Expanded(
              child: currentSelfie == null
                  ? const Center(
                      child: Text(
                        "Отлично! Остался последний шаг. Сделайте селфи, чтобы мы могли удостовериться, что это точно вы.",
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
                            imageBytes: currentSelfie,
                            height: 400, // Оставляем текущую высоту
                            width: selfieWidth, // Устанавливаем 90% ширины экрана
                            fit: BoxFit.cover,
                            onTap: () {
                              // Действие при нажатии на селфи (например, просмотр в полноэкранном режиме)
                            },
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: GestureDetector(
                              onTap: _confirmRetakeSelfie,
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
                    : (currentSelfie == null ? takeSelfie : uploadPhoto),
                child: GradientButton(
                  textButton: currentSelfie == null
                      ? 'Сделать селфи'
                      : isPhotoLoad
                          ? 'Подождите...'
                          : 'Продолжить',
                ),
              ),
            ),
            if (currentSelfie != null && isPhotoLoad)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: LinearProgressIndicator(
                  value: 1.0, // Можно настроить в зависимости от прогресса загрузки
                ),
              ),
          ],
        ),
      ),
    );
  }
}
