import 'dart:io';

import 'package:chatapp_flutter/features/chat/model/chat_model.dart';
import 'package:chatapp_flutter/features/chat/model/message_model.dart';
import 'package:chatapp_flutter/features/chat/model/message_request_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/utils/chat_id.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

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

  // -----------UNFRIENDS USERS-----------
  Future<String> unfriendUser(String chatId, String friendId) async {
    try {
      final batch = _firestore.batch();
      // delete friendship
      batch.delete(_firestore.collection('friendships').doc(chatId));
      // delete chat
      batch.delete(_firestore.collection('chats').doc(chatId));

      // delete all message in chat
      await _firestore
          .collection('messages')
          .where('chatId', isEqualTo: chatId)
          .get()
          .then((snapshot) {
            for (final doc in snapshot.docs) {
              batch.delete(doc.reference);
            }
          });
      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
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

  // send chat message
  Future<String> sendChatMessage(String chatId, String message) async {
    try {
      final currentUser = _auth.currentUser!;
      final messageId = _firestore.collection('messages').doc().id;
      final batch = _firestore.batch();

      // user server timestamp for consistency across devices
      batch.set(_firestore.collection('messages').doc(messageId), {
        'messageId': messageId,
        'chatId': chatId,
        'senderId': currentUser.uid,
        'senderName': currentUser.displayName ?? 'user',
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'user',
        'readBy': {},
      });

      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      if (!chatDoc.exists) return 'Chat not found';
      final chatData = chatDoc.data()!;
      final participants = List<String>.from(chatData['participants']);
      final otherUserId = participants.firstWhere(
        (id) => id != currentUser.uid,
      );

      batch.update(_firestore.collection('chats').doc(chatId), {
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastSenderId': currentUser.uid,
        'unreadCount.${otherUserId}': FieldValue.increment(1),
        'unreadCount.${currentUser.uid}': 0,
      });

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // -----------IMAGE MESSAGES-----------
  Future<String> uploadImage(File imageFile, String chatId) async {
    try {
      final currentUser = _auth.currentUser!;
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${currentUser.uid}.jpg';
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('chat_images')
          .child(chatId)
          .child(fileName);
      final uploadTask = storageRef.putFile(imageFile);
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return e.toString();
    }
  }

  // send image message
  Future<String> sendImageMessage(
    String chatId,
    String imageUrl,
    String? caption,
  ) async {
    try {
      final currentUser = _auth.currentUser!;
      final messageId = _firestore.collection('messages').doc().id;
      final batch = _firestore.batch();

      // create image message
      batch.set(_firestore.collection('messages').doc(messageId), {
        'messageId': messageId,
        'chatId': chatId,
        'senderId': currentUser.uid,
        'senderName': currentUser.displayName ?? 'user',
        'message': caption ?? '',
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'image',
        'readBy': {},
        'imageUrl': imageUrl,
      });

      // update chat with last message
      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      if (!chatDoc.exists) return 'Chat not found';
      final chatData = chatDoc.data()!;
      final participants = List<String>.from(chatData['participants']);
      final otherUserId = participants.firstWhere(
        (id) => id != currentUser.uid,
      );

      batch.update(_firestore.collection('chats').doc(chatId), {
        'lastMessage': caption?.isNotEmpty == true ? caption! : '📸Photo',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastSenderId': currentUser.uid,
        'unreadCount.${otherUserId}': FieldValue.increment(1),
        'unreadCount.${currentUser.uid}': 0,
      });

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> sendImageWithUpload({
    required String chatId,
    required File imageFile,
    String? caption,
  }) async {
    try {
      //  upload image first
      final imageUrl = await uploadImage(imageFile, chatId);
      if (imageUrl.isEmpty) {
        return 'Failed to upload image';
      }

      // send image message
      return await sendImageMessage(chatId, imageUrl, caption);
    } catch (e) {
      return e.toString();
    }
  }
}
