// chat_panel.dart

import 'package:flutter/material.dart';
import 'package:swiper/UI/gradient_button/gradien_button.dart';
import 'package:swiper/repositories/chat/message.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';

class ChatPanel extends StatefulWidget {
  final int? chatId;
  final int recipientId;
  final VoidCallback onMessageSent;

  const ChatPanel({
    Key? key,
    this.chatId,
    required this.recipientId,
    required this.onMessageSent,
  }) : super(key: key);

  @override
  _ChatPanelState createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final TextEditingController _controller = TextEditingController();
  bool _isSending = false;

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isSending = true;
    });

    final localId = UniqueKey().toString();
    Message mess = Message(
      id: -1,
      status: 0, // отправляется
      chatId: widget.chatId,
      recipientId: widget.recipientId,
      content: text,
      senderId: profileStore.userInfo!.id,
      messageType: 'text',
      localId: localId,
      createdAt: DateTime.now().toLocal(),
    );

    await chatStore.sendMessage(mess);

    setState(() {
      _isSending = false;
      _controller.clear();
    });

    widget.onMessageSent();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Контролируем отступы, чтобы панель не была слишком «высокой»
    const double borderWidth = 1.5; // Чуть тоньше рамка
    const double verticalPadding = 4; // Меньше верт. отступ
    const double horizontalPadding = 8;

    const List<Color> gradientColors = [
      Color.fromRGBO(248, 87, 166, 1),
      Color.fromRGBO(32, 189, 255, 1),
    ];

    return Container(
      // Небольшие отступы от краёв экрана
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      color: Colors.white,
      child: Row(
        children: [
          // 1) Поле ввода с градиентной рамкой
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.all(borderWidth),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20 - borderWidth),
                ),
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Введите сообщение',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8, // Чуть меньше, чтобы не было слишком высоко
                    ),
                  ),
                  onSubmitted: (value) => _sendMessage(),
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          // 2) Кнопка отправки с градиентом
          SizedBox(
            width: 44,
            height: 40,
            child: GradientButton(
              isGradientBorder: false,
              gradientColors: gradientColors,
              borderRadius: BorderRadius.circular(40),
              onTap: _isSending ? null : _sendMessage,
              child: _isSending
                  ? CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    )
                  : Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
