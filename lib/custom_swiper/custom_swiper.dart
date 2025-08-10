import 'package:flutter/material.dart';
import 'package:swiper/custom_swiper/swipe_card.dart';
import 'package:swiper/custom_swiper/swipe_controller.dart';
import 'package:swiper/http/matches/matches_http.dart';
import 'package:swiper/repositories/likes/likes_repo.dart';

class CustomSwiper extends StatefulWidget {
  const CustomSwiper({Key? key}) : super(key: key);

  @override
  _CustomSwiperState createState() => _CustomSwiperState();
}

class _CustomSwiperState extends State<CustomSwiper> {
  final SwipeController swipeController = SwipeController();
  List<UserMatchInfo> listUserMatchInfo = [];

  void getMatches() async {
    final data = await MatchesHttp().getMatches();
    if (data is List<UserMatchInfo>) {
      setState(() {
        listUserMatchInfo = data;
      });
    }
  }

  @override
  void initState() {
    getMatches();
    super.initState();
  }

  @override
  void dispose() {
    swipeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: listUserMatchInfo.isEmpty
          ? const Center(
              child: Text(
                "Тут пока пусто, но скоро\nтут появятся новые симпатии",
                textAlign: TextAlign.center,
              ),
            )
          : Stack(
              children: listUserMatchInfo.asMap().entries.map((entry) {
                int index = entry.key;
                UserMatchInfo user = entry.value;

                return SwipeCard(
                  user: user,
                  isFrontCard: index == 0,
                  swipeController: swipeController,
                  onSwipeEnd: () => _handleSwipeEnd(index),
                );
              }).toList(),
            ),
    );
  }

  void _handleSwipeEnd(int index) {
    if (index >= listUserMatchInfo.length) return;
    final UserMatchInfo user = listUserMatchInfo[index];

    MatchesHttp().like(user.userId).then((value) {
      if (value == 0) {
        likesStore.requiredUpdate = true;
      }
    });

    setState(() {
      listUserMatchInfo.removeAt(index);
    });
  }
}
