import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/http/photo_http/photo_http.dart';
import 'package:swiper/repositories/profile/profile.dart';

class AddPhotoPage extends StatefulWidget {
  const AddPhotoPage({super.key});

  @override
  State<AddPhotoPage> createState() => _AddPhotoPageState();
}

class _AddPhotoPageState extends State<AddPhotoPage> {
  Uint8List? currentPhoto;
  String mimetype = "";
  bool isPhotoLoad = false;
  int total = 1;
  int progress = 0;
  bool isAvatar = false;
  late PhotoViewController _photoViewController;

  double scale = 1.0;
  Offset position = Offset.zero;

  @override
  void initState() {
    super.initState();
    _photoViewController = PhotoViewController()
      ..scale = scale
      ..position = position;

    _photoViewController.outputStateStream.listen((state) {
      setState(() {
        scale = state.scale!;
        position = state.position;

        // Логирование изменений
        print("Scale changed: $scale");
        print("Position changed: dx=${position.dx}, dy=${position.dy}");
      });
    });
  }

  @override
  void dispose() {
    _photoViewController.dispose();
    super.dispose();
  }

  Future<void> getPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
        source: ImageSource.gallery, preferredCameraDevice: CameraDevice.rear);

    if (image != null) {
      Uint8List bytes = await image.readAsBytes();
      setState(() {
        currentPhoto = bytes;
        List<String> pathNameImage = image.name.split(".");
        mimetype = pathNameImage.last;

        // Инициализация контроллера после загрузки фото
        _photoViewController = PhotoViewController()
          ..scale = 1.0
          ..position = Offset.zero;

        _photoViewController.outputStateStream.listen((state) {
          setState(() {
            scale = state.scale!;
            position = state.position;
          });
        });
      });
    }
  }

  Future<void> uploadPhoto() async {
    if (isPhotoLoad) return;

    isPhotoLoad = true;
    setState(() {});

    // Получаем размеры контейнера
    final containerSize = MediaQuery.of(context).size;
    final relativeScale = scale; // scale уже является относительным
    final relativePositionX = position.dx / containerSize.width;
    final relativePositionY = position.dy / containerSize.height;

    print("Uploading photo with relative parameters:");
    print("Scale: $relativeScale");
    print("Position X: $relativePositionX");
    print("Position Y: $relativePositionY");

    FormData formData = FormData.fromMap({
      'file':
          MultipartFile.fromBytes(currentPhoto!, filename: 'photo.$mimetype'),
    });

    try {
      int code = await PhotoHttp().uploadUserPhoto(
        formData,
        isAvatar,
        (int total, int progress) {
          setState(() {
            total = total;
            progress = progress;
          });
        },
        relativeScale,
        relativePositionX,
        relativePositionY,
      );

      if (code == 0) {
        profileStore.getUserPhoto();
        Navigator.pop(context);
      }
    } catch (e) {
      print("Error uploading photo: $e");
    } finally {
      isPhotoLoad = false;
      setState(() {});
    }
  }

  Widget _buildHeader() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        height: 77,
        color: Colors.white,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: SvgPicture.asset(
                "assets/svg/back.svg",
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "Назад",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoEditor() {
    return currentPhoto == null
        ? const Expanded(
            child: Center(
              child: Text(
                "Нет выбранного фото",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: Color.fromRGBO(31, 41, 55, 1),
                ),
              ),
            ),
          )
        : Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: PhotoView(
                  controller: _photoViewController,
                  imageProvider: MemoryImage(currentPhoto!),
                  backgroundDecoration:
                      const BoxDecoration(color: Colors.white),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2.0,
                ),
              ),
            ),
          );
  }

  Widget _buildOptions() {
    return currentPhoto != null
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isAvatar = !isAvatar;
                    });
                  },
                  child: Row(
                    children: [
                      Container(
                        height: 30,
                        width: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.blue, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: isAvatar
                            ? Container(
                                height: 21,
                                width: 21,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Сделать аватаром",
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: getPhoto,
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color.fromARGB(255, 223, 222, 222),
                    ),
                    child: const Text("Выбрать новое фото"),
                  ),
                ),
              ],
            ),
          )
        : const SizedBox.shrink();
  }

  Widget _buildUploadButton() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: GestureDetector(
        onTap: currentPhoto == null ? getPhoto : uploadPhoto,
        child: GradientButton(
          textButton: currentPhoto == null ? "Выбрать фото" : "Продолжить",
        ),
      ),
    );
  }

  Widget _buildUploadProgress() {
    return Column(
      children: [
        const Text("Загрузка фотографии..."),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 10,
              width: (MediaQuery.of(context).size.width - 100) *
                  (progress / total),
              color: Colors.blue,
            ),
            Text("${((progress / total) * 100).toInt()}%"),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildPhotoEditor(),
          _buildOptions(),
          if (isPhotoLoad) _buildUploadProgress(),
          _buildUploadButton(),
        ],
      ),
    );
  }
}
