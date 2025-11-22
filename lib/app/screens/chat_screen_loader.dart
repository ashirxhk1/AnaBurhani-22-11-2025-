import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../services/chat_service.dart';
import 'chat_screen.dart';

class ChatScreenLoader extends StatelessWidget {
  final String recipientId;

  const ChatScreenLoader({super.key, required this.recipientId});

  @override
  Widget build(BuildContext context) {
    final chatService = Provider.of<ChatService>(context, listen: false);
    final currentUser = Provider.of<AppUser?>(context);

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    return FutureBuilder<String>(
      future: chatService.getOrCreateChat(
          userId1: currentUser.id,
          userId2: recipientId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final chatId = snapshot.data!;
        return ChatScreen(chatId: chatId, recipientId: recipientId);
      },
    );
  }
}
