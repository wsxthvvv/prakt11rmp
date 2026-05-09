import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:prakt11_chat_app/services/encryption_service.dart';

class ChatService {
  ChatService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String buildChatId(String firstUid, String secondUid) {
    final pair = [firstUid, secondUid]..sort();
    return '${pair.first}_${pair.last}';
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> usersStream() {
    return _firestore.collection('users').snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream(
    String chatId,
  ) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> chatStream(
    String chatId,
  ) {
    return _firestore.collection('chats').doc(chatId).snapshots();
  }

  static Future<void> sendMessage({
    required String receiverId,
    required String plainText,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final trimmedMessage = plainText.trim();
    if (trimmedMessage.isEmpty) return;

    final senderId = currentUser.uid;
    final chatId = buildChatId(senderId, receiverId);
    final encryptedMessage = EncryptionService.encryptText(trimmedMessage);
    final now = FieldValue.serverTimestamp();

    final chatDoc = _firestore.collection('chats').doc(chatId);
    final messageDoc = chatDoc.collection('messages').doc();

    final batch = _firestore.batch();

    batch.set(chatDoc, {
      'chatId': chatId,
      'participants': [senderId, receiverId],
      'lastMessage': encryptedMessage,
      'lastMessageSenderId': senderId,
      'lastMessageAt': now,
    }, SetOptions(merge: true));

    batch.set(messageDoc, {
      'messageId': messageDoc.id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': encryptedMessage,
      'timestamp': now,
    });

    await batch.commit();
  }
}
