// verification.dart
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:swiper/main.dart';
import 'package:swiper/pages/interest/interest.dart';
import 'package:swiper/pages/user_attributes/user_attributes.dart';
import 'package:swiper/pages/verification/scene/access_verification.dart';
import 'package:swiper/pages/verification/scene/denied_verification.dart';
import 'package:swiper/pages/verification/scene/photo.dart';
import 'package:swiper/pages/verification/scene/previewp.dart';
import 'package:swiper/pages/verification/scene/selfy.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:camera/camera.dart';
import 'package:swiper/socket/socket.dart';
import 'package:swiper/widgets/tab_navigator.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  CameraController? controller;
  Uint8List? profilePhoto;
  String profileMimetype = '';
  late PageController _pageController;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    initController();
    _pageController = PageController();

    appSocket.connect();
    print('Socket connection initiated');

    appSocket.socket?.on('verification_update', (data) {
      print('Received verification_update event: $data');
      handleVerificationStatusUpdate(data);
    });
    print('Subscribed to verification_update event');
  }

  @override
  void dispose() {
    _pageController.dispose();
    controller?.dispose();
    appSocket.socket?.off('verification_update');
    super.dispose();
  }

  Future<void> initController() async {
    cameras = await availableCameras();
    controller = CameraController(cameras[1], ResolutionPreset.medium);
    await controller!.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  void nextPage([Uint8List? photo, String? mimetype]) {
    if (photo != null && mimetype != null) {
      profilePhoto = photo;
      profileMimetype = mimetype;
    }
    setState(() {
      currentPage++;
    });
    _pageController.animateToPage(
      currentPage,
      duration: const Duration(milliseconds: 300),
      curve: Curves.linear,
    );
  }

  void handleVerificationStatusUpdate(dynamic data) async {
    String status = data['status'];
    if (status == 'approved') {
      print('Verification approved');
      int code = await profileStore.getMeInfo();
      if (code == 0) {
        bool hasAttributes = profileStore.userInfo?.attributes != null;
        bool hasInterests = (profileStore.userInfo?.interest != null &&
            profileStore.userInfo!.interest.isNotEmpty);

        if (!hasAttributes) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const AttributesScreen(),
            ),
          );
        } else if (!hasInterests) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const InterestPage(
                initialList: [],
                inProfile: false,
              ),
            ),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const TabNavigator(),
            ),
          );
        }
      } else {
        print('Failed to update user info after verification.');
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/auth');
      }
    } else if (status == 'denied') {
      print('Verification denied');
      handleOnRetry();
    }
  }

  void handleOnContinue() async {
    int code = await profileStore.getMeInfo();
    if (code == 0) {
      bool hasAttributes = profileStore.userInfo?.attributes != null;
      bool hasInterests = (profileStore.userInfo?.interest != null &&
          profileStore.userInfo!.interest.isNotEmpty);

      if (!hasAttributes) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const AttributesScreen(),
          ),
        );
      } else if (!hasInterests) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const InterestPage(
              initialList: [],
              inProfile: false,
            ),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const TabNavigator(),
          ),
        );
      }
    } else {
      print('Failed to update user info after verification.');
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/auth');
    }
  }

  void handleOnRetry() {
    setState(() {
      currentPage = 1;
    });
    _pageController.animateToPage(
      currentPage,
      duration: const Duration(milliseconds: 300),
      curve: Curves.linear,
    );
  }

  void handleVerificationResult(int code) {
    if (code == 200) {
      currentPage = 3;
    } else {
      currentPage = 4;
    }
    _pageController.jumpToPage(
      currentPage,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return Container(
        color: Colors.white,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: PageView.builder(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 5,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              return ScenePreview(nextPage: nextPage);
            case 1:
              return ScenePhoto(nextPage: (photo, mimetype) {
                nextPage(photo, mimetype);
              });
            case 2:
              return SceneSelfy(
                profilePhoto: profilePhoto!,
                profileMimetype: profileMimetype,
                handleVerificationResult: handleVerificationResult,
              );
            case 3:
              return VerificationSuccessScene(onContinue: handleOnContinue);
            case 4:
              return VerificationFailedScene(onRetry: handleOnRetry);
            default:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
