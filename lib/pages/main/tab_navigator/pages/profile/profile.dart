import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:image_picker/image_picker.dart';

import 'package:swiper/UI/interest/interest_item_circular.dart';
import 'package:swiper/config.dart';
import 'package:swiper/http/photo_http/photo_http.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/main/tab_navigator/pages/profile/edit_attributes_screen.dart';
import 'package:swiper/pages/settigs/settings.dart';
import 'package:swiper/pages/main/tab_navigator/pages/profile/interesting_update.dart';
import 'package:swiper/pages/profile_reduct/profile_reduct.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/models/enums.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int currentPhotoIndex = 0;
  bool isPhotoLoad = false;
  Uint8List? selectedPhoto;
  String mimetype = "";

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        // 1) Если userInfo == null (или validData == false) -> показываем LOADING
        if (profileStore.userInfo == null || profileStore.validData == false) {
          profileStore.getMeInfo();
          return Scaffold(
            body: Center(
              child: _buildLoadingContent(),
            ),
          );
        }

        // 2) Иначе уже есть userInfo -> строим UI профиля
        return Scaffold(
          // Убираем appBar, если не нужен
          body: ListView(
            physics: const ClampingScrollPhysics(),
            children: [
              _buildPhotoSection(),
              _buildProfileDetails(),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingContent() {
    return const Center(child: CircularProgressIndicator());
  }

  Future<void> _selectAndUploadPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      Uint8List bytes = await image.readAsBytes();
      setState(() {
        selectedPhoto = bytes;
        List<String> pathNameImage = image.name.split(".");
        mimetype = pathNameImage.last;
      });

      await _uploadPhoto();
    }
  }

  Future<void> _uploadPhoto() async {
    if (isPhotoLoad || selectedPhoto == null) return;

    setState(() => isPhotoLoad = true);

    try {
      FormData formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          selectedPhoto!,
          filename: 'photo.$mimetype',
        ),
      });

      int code = await PhotoHttp().uploadUserPhoto(
        formData,
        false,
        (int total, int progress) {
          setState(() {});
        },
        1.0,
        0.0,
        0.0,
      );

      if (code == 0) {
        await profileStore.getUserPhoto();
      }
    } catch (e) {
      debugPrint("Ошибка при загрузке фото: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ошибка при загрузке фото")),
      );
    } finally {
      setState(() => isPhotoLoad = false);
    }
  }

  void _showSettingsMenu() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            _buildSettingsMenuItem("Настройки", const Settings()),
            _buildSettingsMenuItem(
              "Редактировать профиль",
              ProfileReduct(updateVIEW: updateVIEW),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSettingsMenuItem(String text, Widget page) {
    return ListTile(
      leading: Icon(text == "Настройки" ? Icons.settings : Icons.edit),
      title: Text(text),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (context) => page));
      },
    );
  }

  void _showPhotoOptions(BuildContext context, int photoId) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Сделать фото аватаром"),
              onTap: () async {
                Navigator.pop(context);
                await PhotoHttp().setAvatar(photoId);
                await profileStore.getMeInfo(); // обновляем
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Фото установлено как аватар")),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text("Удалить фото"),
              onTap: () async {
                Navigator.pop(context);
                await PhotoHttp().deletePhoto(photoId);
                await profileStore.getMeInfo(); // обновляем
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Фото удалено")),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildPhotoSection() {
    List<Photo> photos = profileStore.photos;

    List<Widget> miniPhotos = [
      GestureDetector(
        onTap: _selectAndUploadPhoto,
        child: Container(
          width: 70,
          height: 70,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.add, size: 40, color: Colors.grey),
        ),
      )
    ];

    miniPhotos.addAll(
      photos.map(
        (photo) => GestureDetector(
          onTap: () {
            setState(() {
              currentPhotoIndex = photos.indexOf(photo);
            });
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: CachedNetworkImageProvider(
                  "${AppConfig.baseAppUrl}${photo.photoUrl}",
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );

    return Column(
      children: [
        Stack(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              height: 400,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: photos.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl:
                            "${AppConfig.baseAppUrl}${photos[currentPhotoIndex].photoUrl}",
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          height: 400,
                          alignment: Alignment.center,
                          color: const Color.fromARGB(255, 129, 129, 128),
                          child: const Text("Загрузка..."),
                        ),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: Text("Нет фото"),
                        ),
                      ),
              ),
            ),
            Positioned(
              top: 15,
              right: 30,
              child: GestureDetector(
                onTap: () {
                  if (photos.isNotEmpty) {
                    _showPhotoOptions(context, photos[currentPhotoIndex].id);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.more_vert,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 70,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: miniPhotos,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileDetails() {
    // Здесь userInfo точно не null (т.к. мы проверяем в build)
    final userInfo = profileStore.userInfo!;

    String name = userInfo.firstName;
    String ageString = userInfo.dateOfBirth.isNotEmpty
        ? _calculateAge(userInfo.dateOfBirth).toString()
        : "";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Text(
            "$name, $ageString",
            style: const TextStyle(
              color: Color.fromRGBO(36, 39, 41, 1),
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "О себе:",
            style: TextStyle(
              color: Color.fromRGBO(54, 67, 77, 0.9),
              fontSize: 19,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 11),
          Text(userInfo.aboutMe),
          const SizedBox(height: 20),
          _buildInterestsSection(),
          const SizedBox(height: 20),
          _buildAttributesSection(),
        ],
      ),
    );
  }

  Widget _buildInterestsSection() {
    final userInfo = profileStore.userInfo!;
    final interests = userInfo.interest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Интересы:",
              style: TextStyle(
                color: Color.fromRGBO(54, 67, 77, 0.9),
                fontSize: 19,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UpdateInteresting(
                      interest: interests,
                      updateVIEW: updateVIEW,
                    ),
                  ),
                ).then((_) async {
                  await profileStore.getMeInfo();
                  setState(() {});
                });
              },
              child: const Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  Text(
                    "(Изменить)",
                    style: TextStyle(
                      color: Color.fromRGBO(39, 159, 250, 0.898),
                      fontSize: 21,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 2.0,
          runSpacing: 2.0,
          children: interests
              .map(
                (interest) => InterestItemCircular(
                  textButton: interest.interestText,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildAttributesSection() {
    final userInfo = profileStore.userInfo!;
    final attrs = userInfo.attributes;

    List<String> attributeChips = [];
    if (attrs != null) {
      if (attrs.height != null) attributeChips.add("${attrs.height} см");
      if (attrs.smokingAttitude != null) {
        attributeChips.add(attrs.smokingAttitude!.value);
      }
      if (attrs.alcoholAttitude != null) {
        attributeChips.add(attrs.alcoholAttitude!.value);
      }
      if (attrs.childrenPreference != null) {
        attributeChips.add(attrs.childrenPreference!.value);
      }
      if (attrs.whatLookingFor != null) {
        attributeChips.add(attrs.whatLookingFor!.value);
      }
      if (attrs.appearance != null) {
        attributeChips.add(attrs.appearance!.value);
      }
      if (attrs.religion != null) {
        attributeChips.add(attrs.religion!.value);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Атрибуты:",
              style: TextStyle(
                color: Color.fromRGBO(54, 67, 77, 0.9),
                fontSize: 19,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditAttributesScreen(),
                  ),
                ).then((_) async {
                  await profileStore.getMeInfo();
                  setState(() {});
                });
              },
              child: const Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  Text(
                    "(Изменить)",
                    style: TextStyle(
                      color: Color.fromRGBO(39, 159, 250, 0.898),
                      fontSize: 21,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (attributeChips.isNotEmpty)
          Wrap(
            spacing: 2.0,
            runSpacing: 2.0,
            children: attributeChips
                .map(
                  (attr) => InterestItemCircular(
                    textButton: attr,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  int _calculateAge(String birthDateString) {
    final birthDate = DateTime.parse(birthDateString);
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  void updateVIEW() {
    setState(() {});
  }
}
