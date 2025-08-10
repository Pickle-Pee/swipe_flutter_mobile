import 'package:flutter/material.dart';
import 'package:swiper/config.dart';
import 'package:swiper/custom_swiper/swipe_controller.dart';
import 'package:swiper/http/matches/matches_http.dart';

class SwipeCard extends StatefulWidget {
  final UserMatchInfo user;
  final bool isFrontCard;
  final SwipeController swipeController;
  final VoidCallback onSwipeEnd;

  const SwipeCard({
    Key? key,
    required this.user,
    required this.isFrontCard,
    required this.swipeController,
    required this.onSwipeEnd,
  }) : super(key: key);

  @override
  _SwipeCardState createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard> {
  Offset position = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: position.dy,
      left: position.dx,
      child: GestureDetector(
        onPanUpdate: (details) {
          if (widget.isFrontCard) {
            setState(() {
              position += details.delta;
            });
          }
        },
        onPanEnd: (details) {
          if (widget.isFrontCard) {
            if (position.dx > 100 || position.dx < -100) {
              widget.onSwipeEnd();
            } else {
              setState(() {
                position = Offset.zero;
              });
            }
          }
        },
        child: Card(
          elevation: 4,
          child: Container(
            width: 300,
            height: 400,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(_getFullImageUrl(widget.user.avatarUrl)),
                fit: BoxFit.cover,
              ),
            ),
            child: Center(
              child: Text(
                widget.user.firstName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getFullImageUrl(String? relativeUrl) {
    if (relativeUrl == null || relativeUrl.isEmpty) {
      return "";
    }

    if (!relativeUrl.startsWith("http")) {
      return "${AppConfig.baseAppUrl}$relativeUrl";
    }

    return relativeUrl;
  }
}
