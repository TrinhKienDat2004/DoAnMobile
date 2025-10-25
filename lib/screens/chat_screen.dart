import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_field.dart';

class ChatScreen extends StatelessWidget {
  final String chatId;
  final String chatName;
  final bool isGroup;
  const ChatScreen({
    super.key,
    required this.chatId,
    required this.chatName,
    this.isGroup = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, _) {
        final messages = chatProvider.getMessages(chatId);
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                isGroup
                    ? const CircleAvatar(
                        backgroundColor: Colors.blue,
                        child: Icon(Icons.group, color: Colors.white),
                      )
                    : const CircleAvatar(
                        backgroundImage:
                            NetworkImage('https://i.pravatar.cc/150?img=1'),
                      ),
                const SizedBox(width: 12),
                Text(chatName),
              ],
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[messages.length - 1 - index];
                    return MessageBubble(message: msg);
                  },
                ),
              ),
              InputField(
                onSend: (text, imageUrl) {
                  chatProvider.sendMessage(
                    chatId: chatId,
                    chatName: chatName,
                    text: text,
                    imageUrl: imageUrl,
                    isGroup: isGroup,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}