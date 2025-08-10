// chat_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:swiper/config.dart';
import 'package:swiper/pages/main/chat_page/chat_page.dart';
import 'package:swiper/pages/main/tab_navigator/pages/notification_screen.dart';
import 'package:swiper/repositories/chat/chat_info.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/socket/socket.dart';
import 'package:intl/intl.dart';
import 'dart:developer';
import 'package:swiper/widgets/app_header.dart';

class ChatTab extends StatefulWidget {
  const ChatTab({super.key});

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Observer(builder: (context) {
        List<ChatInfo> chatList = chatStore.chats.values.toList();

        if (chatList.isEmpty) {
          return Center(
            child: Text(
              'Нет сообщений',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          itemCount: chatList.length,
          itemBuilder: (context, index) {
            final item = chatList[index];

            return Observer(
              key: ValueKey(item.chatId),
              builder: (_) {
                final lastMessage =
                    item.messages.isNotEmpty ? item.messages.last : null;
                final isMe = lastMessage?.senderId == profileStore.userInfo?.id;
                final messageStatusIcon =
                    _getMessageStatusIcon(lastMessage?.status);

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatPage(
                          chatId: item.chatId,
                          recipientId: item.user.userId,
                        ),
                      ),
                    );
                    chatStore.setChatIdUsed(item.chatId);
                    chatStore.readMessages(item.chatId);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    child: Row(
                      children: [
                        // Аватар пользователя
                        Stack(
                          children: [
                            ClipOval(
                              child: item.user.avatarUrl == null
                                  ? Container(
                                      height: 60,
                                      width: 60,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(23),
                                        color: Colors.grey,
                                      ),
                                      child: Text(
                                        item.user.firstName[0],
                                        style: const TextStyle(
                                            fontSize: 24, color: Colors.white),
                                      ),
                                    )
                                  : Image.network(
                                      _getFullAvatarUrl(item.user.avatarUrl),
                                      height: 60,
                                      width: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey,
                                        child: Icon(Icons.error,
                                            color: Colors.red),
                                      ),
                                    ),
                            ),
                            if (item.user.status == 'online')
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  height: 14,
                                  width: 14,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Container(
                                    margin: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(
                                        color: Color(0xFFEFEFEF), width: 1))),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${item.user.firstName}, ${item.user.userAge}",
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            if (isMe &&
                                                messageStatusIcon != null)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 4),
                                                child: Icon(
                                                  messageStatusIcon,
                                                  size: 16,
                                                  color: messageStatusIcon ==
                                                          Icons.done_all
                                                      ? Colors.blue
                                                      : Colors.grey,
                                                ),
                                              ),
                                            Expanded(
                                              child: Text(
                                                lastMessage != null
                                                    ? lastMessage.content
                                                    : 'Нет сообщений',
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (lastMessage?.createdAt != null)
                                        Text(
                                          _formatTime(lastMessage!.createdAt!),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      const SizedBox(height: 6),
                                      if (item.unreadCount > 0)
                                        Container(
                                          height: 20,
                                          alignment: Alignment.center,
                                          constraints: const BoxConstraints(
                                              minWidth: 20),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6),
                                          decoration: BoxDecoration(
                                              color: const Color(0xFF1E88E5),
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          child: Text(
                                            item.unreadCount.toString(),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      }),
    );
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

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now().toLocal();
    if (now.difference(dateTime).inDays == 0) {
      return DateFormat('HH:mm').format(dateTime);
    } else if (now.difference(dateTime).inDays == 1) {
      return 'Вчера';
    } else if (now.difference(dateTime).inDays < 7) {
      return DateFormat.E('ru_RU').format(dateTime);
    } else {
      return DateFormat('dd.MM.yyyy').format(dateTime);
    }
  }

  IconData? _getMessageStatusIcon(int? status) {
    switch (status) {
      case 0:
        return Icons.check;
      case 1:
        return Icons.check;
      case 2:
        return Icons.done_all;
      default:
        return null;
    }
  }
}
