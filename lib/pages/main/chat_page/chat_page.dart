import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mobx/mobx.dart';
import 'package:swiper/config.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/main/chat_page/components/chat_area.dart';
import 'package:swiper/pages/main/chat_page/components/chat_panel.dart';
import 'package:swiper/pages/user_profile/user_profile_page.dart';
import 'package:swiper/repositories/chat/chat_repo.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/socket/socket.dart';
import 'dart:developer';
// import 'package:flutter_windowmanager/flutter_windowmanager.dart';

class ChatPage extends StatefulWidget {
  final int? chatId;
  final int recipientId;

  const ChatPage({
    Key? key,
    this.chatId,
    required this.recipientId,
  }) : super(key: key);

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  UserInChat? userInChat;
  ReactionDisposer? disposer;
  int? _chatId;
  bool _messageSent = false;
  bool _isDisposing = false;
  bool _secureEnabled =
      false; // <-- Добавили: флаг, чтобы знать, что уже включили FLAG_SECURE

  @override
  void initState() {
    super.initState();

    print("Opening ChatPage for recipientId: ${widget.recipientId}");

    // Инициализация чата
    if (widget.chatId != null) {
      _chatId = widget.chatId;
      chatStore.setChatIdUsed(_chatId);
      print("Open existing chat with ID $_chatId");
    } else {
      _createChat();
    }

    // Реакция на изменение chatIdUsed в chatStore
    disposer = reaction<int?>(
      (_) => chatStore.chatIdUsed,
      (chatIdUsed) {
        if (!_isDisposing && chatIdUsed != _chatId) {
          setState(() {
            _chatId = chatIdUsed;
            print("Updated chatId in ChatPage: $_chatId");

            if (_chatId != null && _chatId != -1) {
              final chatInfo = chatStore.chats[_chatId!];
              if (chatInfo != null) {
                userInChat = chatInfo.user;

                // <-- Добавляем проверку подписки
                // if (!_secureEnabled && userInChat?.hasSubscription == true) {
                //   FlutterWindowManager.addFlags(
                //     FlutterWindowManager.FLAG_SECURE,
                //   );
                //   _secureEnabled = true;
                //   print("FLAG_SECURE added for chat with subscription user");
                // }
              }
            }
          });
        }
      },
    );
  }

  // Создание чата, если его не было
  void _createChat() async {
    final chatId = await chatStore.createChat(widget.recipientId);
    if (chatId != null) {
      print("Chat created with ID: $chatId");
      final chatInfo = chatStore.chats[chatId];
      if (chatInfo != null) {
        setState(() {
          userInChat = chatInfo.user;

          if (userInChat != null) {
            print("userInChat => userId=${userInChat!.userId}, "
                "firstName=${userInChat!.firstName}, "
                "hasSubscription=${userInChat!.hasSubscription}");
          }

          // <-- Аналогичная проверка подписки при создании
          // if (!_secureEnabled && userInChat?.hasSubscription == true) {
          //   FlutterWindowManager.addFlags(
          //     FlutterWindowManager.FLAG_SECURE,
          //   );
          //   _secureEnabled = true;
          //   print("FLAG_SECURE added for chat with subscription user");
          // }
        });
      }
    } else {
      print("Failed to create chat.");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось создать чат')),
      );
    }
  }

  @override
  void dispose() {
    _isDisposing = true;
    print("Dispose called for ChatPage");

    // Снимаем флаг, если был установлен
    // if (_secureEnabled) {
    //   FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
    //   print("FLAG_SECURE cleared in dispose");
    // }

    final currentChatId = chatStore.chatIdUsed;
    print("Current chatId in dispose: $currentChatId");

    print("Set chatIdUsed to null");
    disposer?.call();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final currentChatId = chatStore.chatIdUsed;
        print("onWillPop called, currentChatId: $currentChatId");

        if (currentChatId != null) {
          final chatInfo = chatStore.chats[currentChatId];
          if (chatInfo != null) {
            if (chatInfo.messages.isEmpty) {
              print("Chat $currentChatId has 0 messages => deleting chat...");
              appSocket.deleteChat(currentChatId, deleteForBoth: true);
            } else {
              print("Chat $currentChatId has messages => not deleting");
            }
          }
        }

        // Сбрасываем chatIdUsed
        chatStore.setChatIdUsed(null);
        print("Set chatIdUsed to null in onWillPop");

        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor: Colors.white,
        ),
        body: Column(
          children: [
            chatHeader(),
            Expanded(
              child: ChatArea(
                chatId: _chatId,
                recipientId: widget.recipientId,
                onMessageSent: () {
                  setState(() {
                    _messageSent = true;
                  });
                },
              ),
            ),
            ChatPanel(
              chatId: _chatId,
              recipientId: widget.recipientId,
              onMessageSent: () {
                setState(() {
                  _messageSent = true;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget chatHeader() {
    final chatInfo = _chatId != null ? chatStore.chats[_chatId!] : null;
    final user = userInChat ?? chatInfo?.user;

    if (user == null) {
      return const SizedBox(
        height: 60,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return SizedBox(
      height: 60,
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              final currentChatId = chatStore.chatIdUsed;
              if (currentChatId != null) {
                final ci = chatStore.chats[currentChatId];
                if (ci != null && ci.messages.isEmpty) {
                  print("Back button: чат пуст, удаляем chat $currentChatId");
                  appSocket.deleteChat(currentChatId, deleteForBoth: true);
                } else {
                  print("Back button: чат не пуст, не удаляем");
                }
              }
              chatStore.setChatIdUsed(null);
              Navigator.pop(context);
            },
            child: Container(
              width: 50,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 20),
              child:
                  const Icon(Icons.arrow_back, color: Colors.black, size: 24),
            ),
          ),
          const SizedBox(width: 17),
          // Аватар
          user.avatarUrl == null
              ? Container(
                  height: 46,
                  width: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(23),
                    color: Colors.grey,
                  ),
                  child: Text(
                    user.firstName[0],
                    style: const TextStyle(fontSize: 30, color: Colors.white),
                  ),
                )
              : ClipOval(
                  child: Image.network(
                    _getFullAvatarUrl(user.avatarUrl),
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 46,
                      height: 46,
                      color: Colors.grey,
                      child: const Icon(Icons.error, color: Colors.red),
                    ),
                  ),
                ),
          const SizedBox(width: 17),
          // Имя и статус
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${user.firstName}, ${user.userAge}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  user.status,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTapDown: (TapDownDetails details) {
              _showContextMenu(details.globalPosition, user);
            },
            child: Container(
              padding: const EdgeInsets.only(right: 10),
              child: const Icon(Icons.more_vert, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  void _showContextMenu(Offset position, UserInChat user) async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              if (_chatId != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text(
                    'Удалить чат',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteChat(_chatId, user);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _deleteChat(int? chatId, UserInChat user) {
    if (chatId == null) return;
    bool deleteForBoth = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Удалить чат'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Вы уверены, что хотите удалить этот чат?'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(
                        value: deleteForBoth,
                        onChanged: (bool? value) {
                          setState(() {
                            deleteForBoth = value ?? false;
                          });
                        },
                      ),
                      Text('Также удалить у ${user.firstName}'),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Отмена'),
                ),
                TextButton(
                  onPressed: () {
                    appSocket.deleteChat(chatId, deleteForBoth: deleteForBoth);
                    Navigator.pop(context);
                    Navigator.pop(context); // Возвращаемся на предыдущий экран
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Чат удален')),
                    );
                  },
                  child: const Text(
                    'Удалить',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            );
          },
        );
      },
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
}
