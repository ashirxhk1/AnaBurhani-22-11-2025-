import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/chat.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ChatMessage>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList();
    });
  }

  Future<void> sendMessage(String chatId, String senderId, String text) async {
    final message = ChatMessage(
      senderId: senderId,
      text: text,
      createdAt: DateTime.now(),
      isRead: false,
    );
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(message.toFirestore());

    await _firestore.collection('chats').doc(chatId).update({
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> getOrCreateChat(
      {required String userId1, required String userId2}) async {
    final participants = [userId1, userId2]..sort();
    final query = _firestore
        .collection('chats')
        .where('participantIds', isEqualTo: participants);

    final querySnapshot = await query.get();

    if (querySnapshot.docs.isNotEmpty) {
      return querySnapshot.docs.first.id;
    } else {
      final newChat = Chat(participantIds: participants);
      final docRef = await _firestore.collection('chats').add(newChat.toFirestore());
      return docRef.id;
    }
  }
}
