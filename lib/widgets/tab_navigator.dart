import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/filter_page/filter_screen.dart';
import 'package:swiper/pages/main/tab_navigator/pages/chat.dart';
import 'package:swiper/pages/main/tab_navigator/pages/comunication/communication.dart';
import 'package:swiper/pages/main/tab_navigator/pages/like/like.dart';
import 'package:swiper/pages/main/tab_navigator/pages/location_permision.dart';
import 'package:swiper/pages/main/tab_navigator/pages/profile/profile.dart';
import 'package:swiper/pages/settigs/settings.dart';
import 'package:swiper/repositories/banner/bunner_repo.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/socket/socket.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swiper/widgets/app_header.dart';

class TabNavigator extends StatefulWidget {
  const TabNavigator({super.key});

  @override
  State<TabNavigator> createState() => _TabNavigatorState();
}

class _TabNavigatorState extends State<TabNavigator> {
  int _currentIndex = 0;

  final List<Widget> children = [
    const CommunicationTab(), // index 0
    const LikeTab(), // index 1
    const ChatTab(), // index 2
    const ProfileTab(), // index 3
  ];

  @override
  void initState() {
    super.initState();
    chatStore.getChats();
    _checkIfGeoRequested();
  }

  // ------------------------------
  // Логика геолокации и сокета
  // ------------------------------
  Future<void> _checkIfGeoRequested() async {
    final prefs = await SharedPreferences.getInstance();
    bool hasSeenGeoRequest = prefs.getBool('hasSeenGeoRequest') ?? false;

    if (!hasSeenGeoRequest) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LocationPermissionScreen(
            onPermissionGranted: _onGeoPermissionGranted,
          ),
        ),
      );
    } else {
      connectSocket();
      sendGeoLocation();
    }
  }

  void _onGeoPermissionGranted() {
    connectSocket();
    sendGeoLocation();
  }

  void connectSocket() {
    appSocket.connect();
  }

  void sendGeoLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    final coor = await Geolocator.getCurrentPosition();
    UserHttp().setUserGeo(coor.latitude, coor.longitude);
  }

  // ------------------------------
  // Логика вкладок
  // ------------------------------
  void onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  // ------------------------------
  // Открытие экрана фильтров (Communication Tab)
  // ------------------------------
  void _openFilterScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FilterScreen(), // Замените на ваш экран
      ),
    );
  }

  // ------------------------------
  // Открытие экрана настроек (Profile Tab)
  // ------------------------------
  void _openSettingsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const Settings(), // Замените на ваш экран
      ),
    );
  }

  @override
  void dispose() {
    bunnerRepo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Динамически формируем список кнопок справа (actions) в зависимости от текущей вкладки
    final List<Widget> headerActions = [];

    // На вкладке Communication (index = 0) -> кнопка фильтра
    if (_currentIndex == 0) {
      headerActions.add(
        IconButton(
          icon: const Icon(Icons.filter_alt_outlined,
              color: Color.fromARGB(255, 77, 77, 77), size: 35),
          onPressed: _openFilterScreen,
        ),
      );
    }
    // На вкладке Profile (index = 3) -> кнопка настроек
    else if (_currentIndex == 3) {
      headerActions.add(
        IconButton(
          icon: const Icon(Icons.settings,
              color: Color.fromARGB(255, 77, 77, 77), size: 35),
          onPressed: _openSettingsScreen,
        ),
      );
    }
    // На вкладках 1 (Like) и 2 (Chat) -> никаких кнопок

    return Scaffold(
      // "Умная" шапка
      appBar: AppHeader(
        height: 50,
        bottomPadding: 10,
        actions: headerActions,
      ),
      backgroundColor: Colors.white,
      body: children[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        backgroundColor: Colors.white.withOpacity(0.2),
        selectedIconTheme: const IconThemeData(color: Colors.blue),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: onTabTapped,
        currentIndex: _currentIndex,
        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset("assets/svg/comm_tab.svg"),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/svg/like_tab.svg",
              color: _currentIndex == 1
                  ? Colors.blue
                  : const Color.fromRGBO(86, 86, 86, 1),
            ),
            label: 'Like',
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/svg/chat_tab.svg",
              color: _currentIndex == 2
                  ? Colors.blue
                  : const Color.fromRGBO(86, 86, 86, 1),
            ),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/svg/profile_tab.svg",
              color: _currentIndex == 3
                  ? Colors.blue
                  : const Color.fromRGBO(86, 86, 86, 1),
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
