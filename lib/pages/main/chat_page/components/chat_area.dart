// chat_area.dart

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/repositories/chat/message.dart';
import 'package:intl/intl.dart';
import 'dart:developer';

import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/socket/socket.dart';
import 'package:swiper/widgets/voice_message_widget.dart';

class ChatArea extends StatefulWidget {
  final int? chatId;
  final int recipientId;
  final VoidCallback
      onMessageSent; // Callback для отслеживания отправки сообщений

  const ChatArea(
      {Key? key,
      this.chatId,
      required this.recipientId,
      required this.onMessageSent})
      : super(key: key);

  @override
  State<ChatArea> createState() => _ChatAreaState();
}

class _ChatAreaState extends State<ChatArea> {
  final ScrollController _controller = ScrollController();

  late final Radius radius;
  late final BorderRadius borderRadiusMe;
  late final BorderRadius borderRadiusOther;

  @override
  void initState() {
    super.initState();
    // УБИРАЕМ chatStore.setChatIdUsed(widget.chatId)
    // Пусть это делает ChatPage.

    radius = Radius.circular(12);
    borderRadiusMe = BorderRadius.only(
      topLeft: radius,
      topRight: radius,
      bottomLeft: radius,
    );
    borderRadiusOther = BorderRadius.only(
      topLeft: radius,
      topRight: radius,
      bottomRight: radius,
    );

    // Отправляем подтверждение прочтения после первого построения
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sendReadReceipt();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    // НЕ вызываем chatStore.setChatIdUsed(null) здесь
    // Пусть ChatPage сам управляет, когда сбрасывать chatIdUsed
    super.dispose();
  }

  String _formatTime(DateTime? timestamp) {
    if (timestamp == null) {
      return '';
    }
    return DateFormat('HH:mm').format(timestamp);
  }

  void _sendReadReceipt() {
    final chatId = widget.chatId;
    if (chatId != null) {
      final chat = chatStore.chats[chatId];
      if (chat != null) {
        final messageIds = chat.messages
            .where((message) =>
                message.senderId != profileStore.userInfo?.id &&
                message.status != 2)
            .map((message) => message.id)
            .toList();

        if (messageIds.isNotEmpty) {
          appSocket.sendMessageRead(messageIds);
          chatStore.markMessagesAsRead(chatId, messageIds);
        }
      }
    }
  }

  // Метод-помощник для получения иконки на основе статуса
  IconData _getStatusIcon(int status) {
    switch (status) {
      case 2:
        return Icons.done_all; // Прочитано
      case 1:
        return Icons.check; // Доставлено
      case 0:
        return Icons.access_time; // Отправляется
      default:
        return Icons.access_time; // Неизвестный статус
    }
  }

  // Метод-помощник для получения цвета иконки на основе статуса
  Color _getStatusColor(int status) {
    switch (status) {
      case 2:
        return Colors.blue; // Прочитано
      case 1:
        return Colors.grey; // Доставлено
      case 0:
        return Colors.grey; // Отправляется
      default:
        return Colors.grey; // Неизвестный статус
    }
  }

  Widget _buildMessageContent(Message message, bool isMe) {
    switch (message.messageType) {
      case 'text':
        return Text(
          message.content,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
          ),
        );
      case 'image':
        if (message.mediaUrls == null || message.mediaUrls!.isEmpty) {
          return Text(
            "Нет изображения",
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: message.mediaUrls!.map((url) {
            return Container(
              margin: EdgeInsets.only(top: 8),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: progress.expectedTotalBytes != null
                          ? progress.cumulativeBytesLoaded /
                              (progress.expectedTotalBytes ?? 1)
                          : null,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Text(
                    "Ошибка загрузки изображения",
                    style: TextStyle(color: Colors.red),
                  );
                },
              ),
            );
          }).toList(),
        );
      case 'voice':
        if (message.voiceData == null || message.voiceData!.isEmpty) {
          return Text(
            "Нет голосового сообщения",
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
            ),
          );
        }
        return VoiceMessageWidget(
          audioUrl: message.voiceData!,
          isMe: isMe,
        );
      default:
        return Text(
          "Неизвестный тип сообщения",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (context) {
      try {
        if (profileStore.userInfo == null) {
          print(
              "profileStore.userInfo is null. Showing CircularProgressIndicator.");
          return const Center(child: CircularProgressIndicator());
        }

        final chatId = widget.chatId;
        final chat = chatId != null ? chatStore.chats[chatId] : null;

        int? meId = profileStore.userInfo?.id;

        if (meId == null) {
          print(
              "profileStore.userInfo.id is null. Cannot determine message sender.");
          return const SizedBox();
        }

        if (chat == null) {
          print(
              "Chat with ID $chatId not found or chatId is null. Showing empty chat area.");
          return Center(
            child: Text(
              "Нет сообщений. Напишите первое сообщение!",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        print("Building ListView with ${chat.messages.length} messages.");

        return ListView.builder(
          reverse: true,
          controller: _controller,
          itemCount: chat.messages.length,
          itemBuilder: (context, index) {
            final message = chat.messages[chat.messages.length - index - 1];
            return Observer(
              key: ValueKey(message.localId), // Используйте unique localId
              builder: (_) {
                bool isMe = message.senderId == meId;

                // Объявляем statusIcon как nullable
                Icon? statusIcon;
                if (isMe) {
                  statusIcon = Icon(
                    _getStatusIcon(message.status),
                    size: 16,
                    color: _getStatusColor(message.status),
                  );
                }

                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 15),
                      padding: const EdgeInsets.fromLTRB(
                          12, 8, 12, 8), // Уменьшен нижний отступ
                      decoration: BoxDecoration(
                        color: isMe
                            ? const Color.fromRGBO(225, 255, 199, 1)
                            : Colors.white,
                        borderRadius: isMe ? borderRadiusMe : borderRadiusOther,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: Offset(0, 3), // Смещение тени
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Основной контент сообщения
                          Flexible(
                            child: _buildMessageContent(message, isMe),
                          ),
                          SizedBox(width: 8),
                          // Время сообщения
                          Text(
                            _formatTime(message.createdAt),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          if (isMe) SizedBox(width: 4),
                          // Иконка статуса сообщения, только если isMe == true
                          if (isMe && statusIcon != null) statusIcon,
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      } catch (e, stack) {
        log("Error in ChatArea Observer: $e\n$stack");
        return Center(
          child: Text(
            "Ошибка загрузки чата",
            style: TextStyle(color: Colors.red),
          ),
        );
      }
    });
  }
}
