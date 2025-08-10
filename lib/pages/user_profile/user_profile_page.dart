import 'package:flutter/material.dart';
import 'package:swiper/UI/interest/interest_item_circular.dart';
import 'package:swiper/http/photo_http/photo_http.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/config.dart';

class UserProfilePage extends StatefulWidget {
  final int userId;

  const UserProfilePage({Key? key, required this.userId}) : super(key: key);

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  UserInfo? otherUserInfo;
  List<Photo> userPhotos = [];
  bool isLoading = true;
  String? errorMessage;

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

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
    _fetchUserPhotos();
  }

  Future<void> _fetchUserProfile() async {
    try {
      final result = await UserHttp().getUserInfo(widget.userId);
      if (result != null) {
        setState(() {
          otherUserInfo = result;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Не удалось загрузить профиль пользователя.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Произошла ошибка: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _fetchUserPhotos() async {
    try {
      final photos = await PhotoHttp().getUserPhotos(widget.userId);
      setState(() {
        userPhotos = photos;
      });
    } catch (e) {
      print('Ошибка при загрузке фотографий: $e');
    }
  }

  String _getFullAvatarUrl(String? relativeUrl) {
    if (relativeUrl == null || relativeUrl.isEmpty) {
      return "";
    }

    if (!relativeUrl.startsWith("http")) {
      return "${AppConfig.baseAppUrl}$relativeUrl";
    }

    return relativeUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        otherUserInfo!.avatarUrl?.isNotEmpty == true
                            ? CircleAvatar(
                                radius: 60,
                                backgroundImage: NetworkImage(
                                  _getFullAvatarUrl(otherUserInfo!.avatarUrl),
                                ),
                              )
                            : CircleAvatar(
                                radius: 60,
                                child: Text(
                                  otherUserInfo!.firstName[0],
                                  style: TextStyle(fontSize: 40),
                                ),
                              ),
                        SizedBox(height: 20),
                        Text(
                          '${otherUserInfo!.firstName} ${otherUserInfo!.lastName}',
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${_calculateAge(otherUserInfo!.dateOfBirth)} лет',
                          style:
                              TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        SizedBox(height: 20),
                        Text(
                          otherUserInfo!.aboutMe ?? 'Нет информации',
                          style: TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Фотографии',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(height: 10),
                        userPhotos.isEmpty
                            ? Text('Нет фотографий')
                            : GridView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 4,
                                  mainAxisSpacing: 4,
                                ),
                                itemCount: userPhotos.length,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () {
                                      // Реализуйте просмотр фотографии в полноэкранном режиме
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PhotoViewPage(
                                              photoUrl:
                                                  userPhotos[index].photoUrl),
                                        ),
                                      );
                                    },
                                    child: Image.network(
                                      userPhotos[index].photoUrl,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, progress) {
                                        if (progress == null) return child;
                                        return Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      },
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: Icon(Icons.error,
                                              color: Colors.red),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                        SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Интересы',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(height: 10),
                        Wrap(
                          spacing: 2.0,
                          runSpacing: 2.0,
                          children: otherUserInfo!.interest
                              .map(
                                (interest) => InterestItemCircular(
                                  textButton: interest.interestText,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class PhotoViewPage extends StatelessWidget {
  final String photoUrl;

  const PhotoViewPage({Key? key, required this.photoUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Фотография'),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: Image.network(
          photoUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        (loadingProgress.expectedTotalBytes ?? 1)
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => Center(
            child: Icon(Icons.error_outline, color: Colors.red, size: 50),
          ),
        ),
      ),
    );
  }
}
