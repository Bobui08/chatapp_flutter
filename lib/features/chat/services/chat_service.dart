import 'package:chatapp_flutter/features/chat/model/chat_model.dart';
import 'package:chatapp_flutter/features/chat/model/message_model.dart';
import 'package:chatapp_flutter/features/chat/model/message_request_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/utils/chat_id.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // -----------USERS-----------
  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .where('uid', isNotEqualTo: _auth.currentUser!.uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data()))
              .where((user) => user.uid != _auth.currentUser!.uid)
              .toList();
        });
  }

  // -----------ARE USER FRIENDS-----------
  Future<bool> areUsersFriends(String userId1, String userId2) async {
    final chatId = generateChatID(userId1, userId2);
    final chatDoc = await _firestore
        .collection('friendships')
        .doc(chatId)
        .get();
    return chatDoc.exists;
  }

  // -----------ONLINE STATUS-----------
  Future<void> updateUserOnlineStatus(bool isOnline) async {
    if (_auth.currentUser == null) return;
    try {
      await _firestore.collection('users').doc(_auth.currentUser!.uid).update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating online status: $e');
    }
  }

  // -----------MESSAGE REQUEST-----------
  Future<String> sendMessageRequest(
    String receiverId,
    String receiverName,
    String receiverEmail,
  ) async {
    try {
      final currentUser = _auth.currentUser!;
      final requestId = '${currentUser.uid}_$receiverId';
      // get photoURL from firestore user collection
      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();
      String? userPhotoURL;
      if (userDoc.exists) {
        final userModel = UserModel.fromMap(userDoc.data()!);
        userPhotoURL = userModel.photoURL;
      }

      final existingRequest = await _firestore
          .collection('messageRequests')
          .doc(requestId)
          .get();
      if (existingRequest.exists &&
          existingRequest.data()?['status'] == 'pending') {
        return 'Request already sent';
      }

      final request = MessageRequestModel(
        id: requestId,
        senderId: currentUser.uid,
        receiverId: receiverId,
        senderName: currentUser.displayName ?? 'user',
        senderEmail: currentUser.email ?? '',
        status: 'pending',
        createdAt: DateTime.now(),
        photoURL: userPhotoURL ?? '',
      );

      await _firestore
          .collection('messageRequests')
          .doc(requestId)
          .set(request.toMap());

      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Stream<List<MessageRequestModel>> getPendingRequest() {
    if (_auth.currentUser == null || _auth.currentUser!.uid.isEmpty) {
      return Stream.value([]);
    }
    return _firestore
        .collection('messageRequests')
        .where('receiverId', isEqualTo: _auth.currentUser!.uid)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MessageRequestModel.fromMap(doc.data()))
              .toList();
        });
  }

  // accept message request
  Future<String> acceptMessageRequest(String requestId, String senderId) async {
    try {
      final batch = _firestore.batch();
      // update request status
      batch.update(_firestore.collection('messageRequests').doc(requestId), {
        'status': 'accepted',
      });

      // create friendship
      final friendshipId = generateChatID(_auth.currentUser!.uid, senderId);
      batch.set(_firestore.collection('friendships').doc(friendshipId), {
        'participants': [_auth.currentUser!.uid, senderId],
        'createdAt': FieldValue.serverTimestamp(),
      });

      //  create chat
      batch.set(_firestore.collection('chats').doc(friendshipId), {
        'chatId': friendshipId,
        'participants': [_auth.currentUser!.uid, senderId],
        'lastMessage': '',
        'lastSenderId': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount': {_auth.currentUser!.uid: 0, senderId: 0},
      });

      // system message
      final messageId = _firestore.collection('message').doc().id;
      batch.set(_firestore.collection('message').doc(messageId), {
        'messageId': messageId,
        'chatId': friendshipId,
        'senderId': 'system',
        'senderName': 'System',
        'message': 'Request has been accepted. You can now start chatting!',
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'system',
      });
      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // reject message request
  Future<String> rejectMessageRequest(
    String requestId, {
    bool deleteRequest = true,
  }) async {
    try {
      if (deleteRequest) {
        await _firestore.collection('messageRequests').doc(requestId).delete();
      } else {
        await _firestore.collection('messageRequests').doc(requestId).update({
          'status': 'rejected',
        });
      }
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // -----------CHAT-----------
  // add caching for chats
  final Map<String, List<ChatModel>> _chatsCache = {};

  Stream<List<ChatModel>> getUserChats() {
    if (_auth.currentUser == null) return Stream.value([]);
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: _auth.currentUser!.uid)
        // if you have user orderBy and where on same collection then you need to add a indexing
        .orderBy('lastMessageTime', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatModel.fromMap(doc.data()))
              .toList();
        });
  }

  Stream<List<MessageModel>> getChatMessages(
    String chatId, {
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) {
    Query query = _firestore
        .collection('messages')
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .limit(limit);
    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => MessageModel.fromMap(doc.data() as Map<String, dynamic>),
          )
          .toList();
    });
  }
}
