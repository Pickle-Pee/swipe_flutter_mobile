import 'package:flutter/material.dart';
import 'package:swiper/pages/auth/reg_page/scene/code.dart';
import 'package:swiper/pages/auth/reg_page/scene/number.dart';
import 'package:swiper/pages/auth/reg_page/scene/personal_info.dart';

abstract class RegistrationSceneWidgets {
  Widget text();
  Widget body();
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final PageController _controller = PageController();
  int currentPage = 0;

  void nextStep() {
    if (currentPage < _scenes.length - 1) {
      _controller.animateToPage(currentPage + 1,
          duration: const Duration(milliseconds: 300), curve: Curves.linear);
      setState(() {
        currentPage++;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  late final List<Widget> _scenes = [
    ScenePersonalInfo(nextStep: nextStep),
    SceneNumber(nextStep: nextStep),
    SceneCode(nextStep: nextStep),
    // После ввода кода — верификация и далее логика в VerificationPage
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.white,
      ),
      body: PageView.builder(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _scenes.length,
        itemBuilder: (context, index) {
          return _scenes[index];
        },
      ),
    );
  }
}
