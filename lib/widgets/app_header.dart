import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/widgets/bunner.dart';

class AppHeader extends StatefulWidget implements PreferredSizeWidget {
  final List<Widget>? actions;
  final Widget? leading;
  final String? title;
  final double height;
  final double bottomPadding;

  const AppHeader({
    Key? key,
    this.actions,
    this.leading,
    this.title,
    this.height = 50.0,
    this.bottomPadding = 10.0,
  }) : super(key: key);

  @override
  State<AppHeader> createState() => _AppHeaderState();

  // Важно: здесь мы возвращаем ту высоту, которую хотим занимать без учёта системных отступов.
  // Но т.к. мы будем вручную учитываться через MediaQuery, можно оставить height + bottomPadding.
  @override
  Size get preferredSize => Size.fromHeight(height + bottomPadding);
}

class _AppHeaderState extends State<AppHeader> {
  bool isLoadingSubscription = true; // Грузим статус
  bool isSubscriptionActive = false; // Подписка активна?

  @override
  void initState() {
    super.initState();
    _loadSubscriptionStatus();
  }

  Future<void> _loadSubscriptionStatus() async {
    try {
      final userInfo = await UserHttp().getMeInfo();
      if (!mounted) return;
      setState(() {
        isLoadingSubscription = false;
        isSubscriptionActive = userInfo?.isSubscription ?? false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingSubscription = false);
      debugPrint("Ошибка при загрузке статуса подписки: $e");
    }
  }

  void _openBunner() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const Bunner()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Считаем системные отступы сверху (Status Bar) и снизу (Nav Bar, жесты и т.д.)
    final double systemTop = MediaQuery.of(context).padding.top;
    final double systemBottom = MediaQuery.of(context).padding.bottom;

    // Плюс наши кастомные 10 пикселей сверху и 10 пикселей снизу
    final double extraTop = systemTop + 10;
    final double extraBottom = systemBottom + 10;

    // Итого высота шапки = базовая высота + нижний отступ + системные + наши 10
    final double totalHeight =
        widget.height + widget.bottomPadding + extraTop + extraBottom;

    return Container(
      color: Colors.white,
      // Указываем общую высоту, включая системные отступы и наши дополнения
      height: totalHeight,
      // Внутри используем паддинги
      child: Padding(
        // Сверху +10 пикселей от системного StatusBar
        // Снизу +10 пикселей от системного BottomBar
        padding: EdgeInsets.only(top: extraTop, bottom: extraBottom),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // --------- Текст или логотип по центру ---------
            Center(
              child: widget.title != null
                  ? Text(
                      widget.title!,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    )
                  : SvgPicture.asset("assets/svg/app_logo.svg"),
            ),

            // --------- Кнопки справа (actions) ---------
            if (widget.actions != null && widget.actions!.isNotEmpty)
              Positioned(
                right: 0,
                child: Row(children: widget.actions!),
              ),

            // --------- Слева: leading или наша логика «СвайпUP» ---------
            Positioned(
              left: 20,
              child:
                  widget.leading != null ? widget.leading! : _buildLeftArea(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftArea() {
    if (isLoadingSubscription) {
      // Крутилка
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (isSubscriptionActive) {
      // Если подписка активна → ничего не рисуем
      return const SizedBox.shrink();
    }
    // Иначе → СвайпUP (шиммер)
    return InkWell(
      onTap: _openBunner,
      child: _buildShimmerGradientText("СвайпUP"),
    );
  }

  Widget _buildGradientText(String text) {
    final gradient = const LinearGradient(
      colors: [
        Color(0xFFF857A6),
        Color(0xFF20BDFF),
      ],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );
    return ShaderMask(
      shaderCallback: (Rect bounds) => gradient.createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildShimmerGradientText(String text) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFF857A6),
      highlightColor: const Color(0xFF20BDFF),
      period: const Duration(seconds: 1),
      child: _buildGradientText(text),
    );
  }
}
