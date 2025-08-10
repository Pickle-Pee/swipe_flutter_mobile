// like_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_gradient_text/flutter_gradient_text.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:swiper/pages/main/tab_navigator/pages/like/item.dart';
import 'package:swiper/repositories/likes/likes_repo.dart';
import 'package:swiper/widgets/app_header.dart';


class LikeTab extends StatefulWidget {
  const LikeTab({super.key});

  @override
  State<LikeTab> createState() => _LikeTabState();
}

class _LikeTabState extends State<LikeTab> {
  int currentCategoryLike = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(left: 20, right: 20, top: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        currentCategoryLike = 0;
                      });
                    },
                    child: categoryLike(0, "Ты нравишься"),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        currentCategoryLike = 1;
                      });
                    },
                    child: categoryLike(1, "Твои лайки"),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        currentCategoryLike = 2;
                      });
                    },
                    child: categoryLike(2, "Избранное"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          Observer(
            builder: (context) {
              return currentListByCategory();
            },
          ),
        ],
      ),
    );
  }

  Widget currentListByCategory() {
    List<CardInfo> currentList = [];
    bool showChatButton = true;

    if (currentCategoryLike == 0) {
      if (likesStore.requiredUpdatemeliked) {
        likesStore.getListMeLiked();
      }
      currentList = likesStore.melikedList;
      showChatButton = false; // Кнопка не отображается в категории "Ты нравишься"
    } else if (currentCategoryLike == 1) {
      if (likesStore.requiredUpdate) {
        likesStore.getListLikes();
      }
      currentList = likesStore.likesList;
      showChatButton = true; // Кнопка отображается
    } else if (currentCategoryLike == 2) {
      if (likesStore.requiredUpdateFavorite) {
        likesStore.getListFavorite();
      }
      currentList = likesStore.favoriteList;
      showChatButton = true; // Кнопка отображается
    }

    print(currentList);

    return Expanded(
      child: ListView.builder(
        itemCount: currentList.length,
        itemBuilder: (context, index) {
          return LikeItem(
            cardInfo: currentList[index],
            showChatButton: showChatButton, // Передаём параметр
          );
        },
      ),
    );
  }

  Widget categoryLike(int index, String text) {
    if (currentCategoryLike == index) {
      return Container(
        alignment: Alignment.center,
        color: const Color.fromRGBO(244, 244, 244, 1),
        padding: const EdgeInsets.symmetric(vertical: 20),
        width: (MediaQuery.of(context).size.width - 40) / 3,
        child: GradientText(
          Text(
            text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
          ),
          colors: const [
            Color.fromRGBO(230, 40, 133, 1),
            Color.fromRGBO(0, 154, 218, 1),
          ],
        ),
      );
    }
    return Container(
      alignment: Alignment.center,
      color: const Color.fromRGBO(217, 217, 217, 1),
      padding: const EdgeInsets.symmetric(vertical: 20),
      width: (MediaQuery.of(context).size.width - 40) / 3,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
      ),
    );
  }
}
