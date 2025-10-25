import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/message_model.dart';
import '../services/notification_service.dart';

class ChatProvider extends ChangeNotifier {
  // Dữ liệu mẫu cho 3 người chat và 1 group
  final List<Map<String, dynamic>> chats = [
    {
      'id': '1',
      'name': 'Alice',
      'avatar': 'https://i.pravatar.cc/150?img=1',
      'isGroup': false,
    },
    {
      'id': '2',
      'name': 'Bob',
      'avatar': 'https://i.pravatar.cc/150?img=2',
      'isGroup': false,
    },
    {
      'id': '3',
      'name': 'Flutter Devs',
      'avatar': null,
      'isGroup': true,
    },
  ];

  // Map<chatId, List<MessageModel>>
  final Map<String, List<MessageModel>> messages = {};
  bool notificationsEnabled = true;
  bool isDarkMode = false;

  late IO.Socket socket;
  final String myId = 'me'; // Giả lập user hiện tại

  ChatProvider() {
    _initSocket();
    _initSampleMessages();
  }

  void _initSampleMessages() {
    messages['1'] = [
      MessageModel(
        id: 'm1',
        senderId: '1',
        senderName: 'Alice',
        text: 'Hi there!',
        imageUrl: null,
        time: DateTime.now().subtract(const Duration(minutes: 5)),
        isMe: false,
      ),
      MessageModel(
        id: 'm2',
        senderId: myId,
        senderName: 'Me',
        text: 'Hello Alice 👋',
        imageUrl: null,
        time: DateTime.now().subtract(const Duration(minutes: 4)),
        isMe: true,
      ),
    ];
    messages['2'] = [
      MessageModel(
        id: 'm3',
        senderId: '2',
        senderName: 'Bob',
        text: 'Hey!',
        imageUrl: null,
        time: DateTime.now().subtract(const Duration(minutes: 10)),
        isMe: false,
      ),
    ];
    messages['3'] = [
      MessageModel(
        id: 'm4',
        senderId: '1',
        senderName: 'Alice',
        text: 'Hello group!',
        imageUrl: null,
        time: DateTime.now().subtract(const Duration(minutes: 20)),
        isMe: false,
      ),
      MessageModel(
        id: 'm5',
        senderId: myId,
        senderName: 'Me',
        text: 'Hi all 👋',
        imageUrl: null,
        time: DateTime.now().subtract(const Duration(minutes: 19)),
        isMe: true,
      ),
    ];
  }

  void _initSocket() {
    socket = IO.io('http://10.0.2.2:3000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    // register listeners BEFORE connecting
    socket.onConnect((_) {
      debugPrint('Socket connected: ${socket.id}');
    });

    socket.on('message', (data) {
      try {
        // data should include chatId from server
        final msg = MessageModel.fromJson(data, myId);
        final String chatId = (data is Map && data['chatId'] != null)
            ? data['chatId'].toString()
            : msg.senderId;

        messages[chatId] = messages[chatId] ?? [];
        messages[chatId]!.add(msg);

        if (notificationsEnabled) {
          NotificationService().showNotification(
            title: msg.senderName,
            body: msg.text,
          );
        }

        notifyListeners();
      } catch (e) {
        debugPrint('Error handling incoming message: $e');
      }
    });

    socket.onDisconnect((_) {
      debugPrint('Socket disconnected');
    });

    socket.connect();
  }

  List<MessageModel> getMessages(String chatId) => messages[chatId] ?? [];

  void joinRoom(String chatId) {
    if (socket.connected) socket.emit('joinRoom', {'chatId': chatId});
  }

  void leaveRoom(String chatId) {
    if (socket.connected) socket.emit('leaveRoom', {'chatId': chatId});
  }

  void sendMessage({
    required String chatId,
    required String chatName,
    String? imageUrl,
    required String text,
    bool isGroup = false,
  }) {
    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: myId,
      senderName: 'Me',
      imageUrl: imageUrl,
      text: text,
      time: DateTime.now(),
      isMe: true,
    );
    messages[chatId] = messages[chatId] ?? [];
    messages[chatId]!.add(msg);

    // ensure joined before sending (safe to call)
    joinRoom(chatId);

    // Gửi qua socket
    socket.emit('message', {
      ...msg.toJson(),
      'chatId': chatId,
      'isGroup': isGroup,
    });

    if (notificationsEnabled) {
      NotificationService().showNotification(
        title: chatName,
        body: text,
      );
    }
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    notificationsEnabled = value;
    notifyListeners();
  }

  void toggleTheme(bool value) {
    isDarkMode = value;
    notifyListeners();
  }

  @override
  void dispose() {
    try {
      socket.dispose();
    } catch (_) {}
    super.dispose();
  }
}