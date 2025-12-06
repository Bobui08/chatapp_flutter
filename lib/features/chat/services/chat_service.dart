import 'dart:io';
import 'package:chatapp_flutter/core/constants/firestore_constants.dart';

import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:chatapp_flutter/models/message_model.dart';
import 'package:chatapp_flutter/models/message_request_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/utils/chat_id.dart';
import 'package:uuid/uuid.dart';
import 'package:chatapp_flutter/core/services/supabase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chatapp_flutter/core/providers/media_compression_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_service.g.dart';

@riverpod
ChatService chatService(ChatServiceRef ref) {
  return ChatService(ref);
}

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ChatServiceRef _ref;

  ChatService(this._ref);

  // -----------USERS-----------
  Stream<List<UserModel>> getAllUsers() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection(FirestoreConstants.usersCollection)
        .where('uid', isNotEqualTo: currentUser.uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data()))
              .where((user) => user.uid != currentUser.uid)
              .toList();
        });
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore
          .collection(FirestoreConstants.usersCollection)
          .doc(userId)
          .get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  // -----------SEARCH USERS-----------
  Future<List<UserModel>> searchUsers(String query) async {
    if (query.isEmpty) return [];

    try {
      final snapshot = await _firestore
          .collection(FirestoreConstants.usersCollection)
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: '$query\uf8ff')
          .get();

      final users = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .where((user) => user.uid != _auth.currentUser?.uid)
          .toList();

      return users;
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  // -----------ARE USER FRIENDS-----------
  Future<bool> areUsersFriends(String userId1, String userId2) async {
    final chatId = generateChatID(userId1, userId2);
    final chatDoc = await _firestore
        .collection(FirestoreConstants.friendshipsCollection)
        .doc(chatId)
        .get();
    return chatDoc.exists;
  }

  // -----------SOFT DELETE CHAT (for current user only)-----------
  Future<String> softDeleteChat(String chatId) async {
    try {
      final currentUserId = _auth.currentUser!.uid;

      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .update({
            'deletedBy': FieldValue.arrayUnion([currentUserId]),
            'deletedAt.$currentUserId': FieldValue.serverTimestamp(),
          });

      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // -----------RESTORE DELETED CHAT-----------
  Future<String> restoreChat(String chatId) async {
    try {
      final currentUserId = _auth.currentUser!.uid;

      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .update({
            'deletedBy': FieldValue.arrayRemove([currentUserId]),
          });

      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // -----------GET OR CREATE NEW CONVERSATION-----------
  Future<String> getOrCreateNewConversation(String otherUserId) async {
    try {
      final currentUserId = _auth.currentUser!.uid;

      final sortedIds = [currentUserId, otherUserId]..sort();
      final deterministicChatId = '${sortedIds[0]}_${sortedIds[1]}';

      // Check if chat already exists
      final existingChatDoc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(deterministicChatId)
          .get();

      if (existingChatDoc.exists) {
        return deterministicChatId;
      }

      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(deterministicChatId)
          .set({
            'chatId': deterministicChatId,
            'participants': [currentUserId, otherUserId],
            'lastMessage': '',
            'lastMessageTime': FieldValue.serverTimestamp(),
            'lastSenderId': '',
            'unreadCount': {currentUserId: 0, otherUserId: 0},
            'deletedBy': [],
            'deletedAt': {},
            'createdAt': FieldValue.serverTimestamp(),
          });

      return deterministicChatId;
    } catch (e) {
      print('Error creating new conversation: $e');
      return '';
    }
  }

  // -----------HARD DELETE (UNFRIEND) - Keep this for unfriend feature-----------
  Future<String> unfriendUser(String chatId, String friendId) async {
    try {
      final batch = _firestore.batch();

      // delete friendship
      batch.delete(
        _firestore
            .collection(FirestoreConstants.friendshipsCollection)
            .doc(chatId),
      );

      // delete chat
      batch.delete(
        _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId),
      );

      // delete all message in chat
      final messagesSnapshot = await _firestore
          .collection(FirestoreConstants.messagesCollection)
          .where('chatId', isEqualTo: chatId)
          .get();

      for (final doc in messagesSnapshot.docs) {
        batch.delete(doc.reference);
      }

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
      await _firestore
          .collection(FirestoreConstants.usersCollection)
          .doc(_auth.currentUser!.uid)
          .update({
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
          .collection(FirestoreConstants.usersCollection)
          .doc(currentUser.uid)
          .get();
      String? userPhotoURL;
      if (userDoc.exists) {
        final userModel = UserModel.fromMap(userDoc.data()!);
        userPhotoURL = userModel.photoURL;
      }

      final existingRequest = await _firestore
          .collection(FirestoreConstants.messageRequestsCollection)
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
          .collection(FirestoreConstants.messageRequestsCollection)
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
        .collection(FirestoreConstants.messageRequestsCollection)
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
      batch.update(
        _firestore
            .collection(FirestoreConstants.messageRequestsCollection)
            .doc(requestId),
        {'status': 'accepted'},
      );

      // create friendship
      final friendshipId = generateChatID(_auth.currentUser!.uid, senderId);
      batch.set(
        _firestore
            .collection(FirestoreConstants.friendshipsCollection)
            .doc(friendshipId),
        {
          'participants': [_auth.currentUser!.uid, senderId],
          'createdAt': FieldValue.serverTimestamp(),
        },
      );

      //  create chat
      batch.set(
        _firestore
            .collection(FirestoreConstants.chatsCollection)
            .doc(friendshipId),
        {
          'chatId': friendshipId,
          'participants': [_auth.currentUser!.uid, senderId],
          'lastMessage': '',
          'lastSenderId': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'unreadCount': {_auth.currentUser!.uid: 0, senderId: 0},
        },
      );

      // system message
      final messageId = _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc()
          .id;
      batch.set(
        _firestore
            .collection(FirestoreConstants.messagesCollection)
            .doc(messageId),
        {
          'messageId': messageId,
          'chatId': friendshipId,
          'senderId': 'system',
          'senderName': 'System',
          'message': 'Request has been accepted. You can now start chatting!',
          'timestamp': FieldValue.serverTimestamp(),
          'type': 'system',
        },
      );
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
        await _firestore
            .collection(FirestoreConstants.messageRequestsCollection)
            .doc(requestId)
            .delete();
      } else {
        await _firestore
            .collection(FirestoreConstants.messageRequestsCollection)
            .doc(requestId)
            .update({'status': 'rejected'});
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
    final currentUserId = _auth.currentUser!.uid;

    return _firestore
        .collection(FirestoreConstants.chatsCollection)
        .where('participants', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .limit(20)
        .snapshots(includeMetadataChanges: false)
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatModel.fromMap(doc.data()))
              .where((chat) => !chat.isDeletedBy(currentUserId))
              .toList();
        });
  }

  // Get single chat by ID (useful for restored chats not in the list yet)
  Future<ChatModel?> getChat(String chatId) async {
    try {
      final doc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .get();
      if (doc.exists && doc.data() != null) {
        return ChatModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting chat: $e');
      return null;
    }
  }

  Stream<List<MessageModel>> getChatMessages(
    String chatId, {
    int limit = 20,
    DocumentSnapshot? lastDocument,
    DateTime? startAfter,
  }) {
    Query query = _firestore
        .collection(FirestoreConstants.messagesCollection)
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.where(
        'timestamp',
        isGreaterThan: Timestamp.fromDate(startAfter),
      );
    }

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }
    // Get server-confirmed data only (no local pending writes)
    return query.snapshots(includeMetadataChanges: false).map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => MessageModel.fromMap(doc.data() as Map<String, dynamic>),
          )
          .toList();
    });
  }

  // fetch older messages
  Future<List<MessageModel>> fetchOlderMessages(
    String chatId, {
    required int limit,
    DocumentSnapshot? lastDocument,
    DateTime? startAfter,
  }) async {
    Query query = _firestore
        .collection(FirestoreConstants.messagesCollection)
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.where(
        'timestamp',
        isGreaterThan: Timestamp.fromDate(startAfter),
      );
    }

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => MessageModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  // send chat message
  Future<String> sendChatMessage(String chatId, String message) async {
    try {
      final currentUser = _auth.currentUser!;

      // Check if conversation is soft deleted
      final chatDoc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .get();
      if (!chatDoc.exists) return 'Chat not found';

      final chatData = chatDoc.data()!;
      final deletedBy = List<String>.from(chatData['deletedBy'] ?? []);
      final participants = List<String>.from(chatData['participants']);

      // Find the other user
      final otherUserId = participants.firstWhere(
        (id) => id != currentUser.uid,
        orElse: () => '',
      );

      final usersToRestore = <String>[];

      if (deletedBy.contains(currentUser.uid)) {
        usersToRestore.add(currentUser.uid);
      }

      if (otherUserId.isNotEmpty && deletedBy.contains(otherUserId)) {
        usersToRestore.add(otherUserId);
      }

      if (usersToRestore.isNotEmpty) {
        await _firestore
            .collection(FirestoreConstants.chatsCollection)
            .doc(chatId)
            .update({'deletedBy': FieldValue.arrayRemove(usersToRestore)});
      }

      final messageId = _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc()
          .id;
      final batch = _firestore.batch();

      batch.set(
        _firestore
            .collection(FirestoreConstants.messagesCollection)
            .doc(messageId),
        {
          'messageId': messageId,
          'chatId': chatId,
          'senderId': currentUser.uid,
          'senderName': currentUser.displayName ?? 'user',
          'message': message,
          'timestamp': FieldValue.serverTimestamp(),
          'type': 'user',
          'readBy': {},
        },
      );

      // Build update map for all participants
      final updateData = <String, dynamic>{
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastSenderId': currentUser.uid,
        'unreadCount.${currentUser.uid}': 0,
      };

      // Increment unread for ALL participants except sender
      for (final participantId in participants) {
        if (participantId != currentUser.uid) {
          updateData['unreadCount.$participantId'] = FieldValue.increment(1);
        }
      }

      batch.update(
        _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId),
        updateData,
      );

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // -----------IMAGE MESSAGES-----------
  Future<String> uploadImage(File imageFile, String chatId) async {
    try {
      // Compress image before upload
      final compressionService = _ref.read(mediaCompressionServiceProvider);
      final compressedFile = await compressionService.compressImage(imageFile);
      final fileToUpload = compressedFile ?? imageFile;

      final currentUser = _auth.currentUser!;
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${currentUser.uid}.jpg';
      final filePath = '$chatId/$fileName';

      // Upload to Supabase Storage
      final publicUrl = await SupabaseService.uploadFile(
        bucket: 'chat_images',
        path: filePath,
        file: fileToUpload,
      );

      if (publicUrl == null || publicUrl.isEmpty) {
        throw Exception('Failed to upload image to Supabase');
      }

      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return '';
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
      final messageId = _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc()
          .id;
      final batch = _firestore.batch();

      // create image message
      batch.set(
        _firestore
            .collection(FirestoreConstants.messagesCollection)
            .doc(messageId),
        {
          'messageId': messageId,
          'chatId': chatId,
          'senderId': currentUser.uid,
          'senderName': currentUser.displayName ?? 'user',
          'message': caption ?? '',
          'timestamp': FieldValue.serverTimestamp(),
          'type': 'image',
          'readBy': {},
          'imageUrl': imageUrl,
        },
      );

      // update chat with last message
      final chatDoc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .get();
      if (!chatDoc.exists) return 'Chat not found';
      final chatData = chatDoc.data()!;
      final participants = List<String>.from(chatData['participants']);
      final otherUserId = participants.firstWhere(
        (id) => id != currentUser.uid,
      );

      // Restore chat for other user if they deleted it
      final deletedBy = List<String>.from(chatData['deletedBy'] ?? []);
      if (deletedBy.contains(otherUserId)) {
        await _firestore
            .collection(FirestoreConstants.chatsCollection)
            .doc(chatId)
            .update({
              'deletedBy': FieldValue.arrayRemove([otherUserId]),
            });
      }

      // Build update map for all participants
      final updateData = <String, dynamic>{
        'lastMessage': caption?.isNotEmpty == true ? caption! : '📸 Photo',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastSenderId': currentUser.uid,
        'unreadCount.${currentUser.uid}': 0,
      };

      // Increment unread for ALL participants except sender
      for (final participantId in participants) {
        if (participantId != currentUser.uid) {
          updateData['unreadCount.$participantId'] = FieldValue.increment(1);
        }
      }

      batch.update(
        _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId),
        updateData,
      );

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

  // -----------MULTI-IMAGE MESSAGES-----------
  Future<List<String>> uploadImages(
    List<File> imageFiles,
    String chatId,
  ) async {
    try {
      final List<String> imageUrls = [];
      for (final imageFile in imageFiles) {
        final url = await uploadImage(imageFile, chatId);
        if (url.isNotEmpty) {
          imageUrls.add(url);
        }
      }
      return imageUrls;
    } catch (e) {
      print('Error uploading images: $e');
      return [];
    }
  }

  Future<String> sendImagesMessage(
    String chatId,
    List<String> imageUrls,
    String? caption,
  ) async {
    try {
      final currentUser = _auth.currentUser!;
      final messageId = _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc()
          .id;
      final batch = _firestore.batch();

      // create image message
      batch.set(
        _firestore
            .collection(FirestoreConstants.messagesCollection)
            .doc(messageId),
        {
          'messageId': messageId,
          'chatId': chatId,
          'senderId': currentUser.uid,
          'senderName': currentUser.displayName ?? 'user',
          'message': caption ?? '',
          'timestamp': FieldValue.serverTimestamp(),
          'type': 'image',
          'readBy': {},
          'imageUrl': imageUrls.first,
          'imageUrls': imageUrls,
        },
      );

      // update chat with last message
      final chatDoc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .get();
      if (!chatDoc.exists) return 'Chat not found';
      final chatData = chatDoc.data()!;
      final participants = List<String>.from(chatData['participants']);
      final otherUserId = participants.firstWhere(
        (id) => id != currentUser.uid,
      );

      // Restore chat for other user if they deleted it
      final deletedBy = List<String>.from(chatData['deletedBy'] ?? []);
      if (deletedBy.contains(otherUserId)) {
        await _firestore
            .collection(FirestoreConstants.chatsCollection)
            .doc(chatId)
            .update({
              'deletedBy': FieldValue.arrayRemove([otherUserId]),
            });
      }

      batch.update(
        _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId),
        {
          'lastMessage': caption?.isNotEmpty == true
              ? caption!
              : '📸 ${imageUrls.length} Photos',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'lastSenderId': currentUser.uid,
          'unreadCount.$otherUserId': FieldValue.increment(1),
          'unreadCount.${currentUser.uid}': 0,
        },
      );

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> sendImagesWithUpload({
    required String chatId,
    required List<File> imageFiles,
    String? caption,
  }) async {
    try {
      //  upload images first
      final imageUrls = await uploadImages(imageFiles, chatId);
      if (imageUrls.isEmpty) {
        return 'Failed to upload images';
      }

      // send images message
      return await sendImagesMessage(chatId, imageUrls, caption);
    } catch (e) {
      return e.toString();
    }
  }

  // -----------AUDIO MESSAGES-----------
  Future<String> uploadAudio(File audioFile, String chatId) async {
    try {
      final currentUser = _auth.currentUser!;
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${currentUser.uid}.m4a';
      final filePath = '$chatId/$fileName';

      // Upload to Supabase Storage
      final publicUrl = await SupabaseService.uploadFile(
        bucket: 'voice_messages',
        path: filePath,
        file: audioFile,
      );

      if (publicUrl == null || publicUrl.isEmpty) {
        throw Exception('Failed to upload audio to Supabase');
      }

      return publicUrl;
    } catch (e) {
      print('Error uploading audio: $e');
      return '';
    }
  }

  // send audio message
  Future<String> sendAudioMessage(
    String chatId,
    String audioUrl,
    int audioDuration,
  ) async {
    try {
      final currentUser = _auth.currentUser!;
      final messageId = _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc()
          .id;
      final batch = _firestore.batch();

      // create audio message
      batch.set(
        _firestore
            .collection(FirestoreConstants.messagesCollection)
            .doc(messageId),
        {
          'messageId': messageId,
          'chatId': chatId,
          'senderId': currentUser.uid,
          'senderName': currentUser.displayName ?? 'user',
          'message': '🎤 Voice message',
          'timestamp': FieldValue.serverTimestamp(),
          'type': 'audio',
          'readBy': {},
          'audioUrl': audioUrl,
          'audioDuration': audioDuration,
        },
      );

      // update chat with last message
      final chatDoc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .get();
      if (!chatDoc.exists) return 'Chat not found';
      final chatData = chatDoc.data()!;
      final participants = List<String>.from(chatData['participants']);
      final otherUserId = participants.firstWhere(
        (id) => id != currentUser.uid,
      );

      // Restore chat for other user if they deleted it
      final deletedBy = List<String>.from(chatData['deletedBy'] ?? []);
      if (deletedBy.contains(otherUserId)) {
        await _firestore
            .collection(FirestoreConstants.chatsCollection)
            .doc(chatId)
            .update({
              'deletedBy': FieldValue.arrayRemove([otherUserId]),
            });
      }

      // Build update map for all participants
      final updateData = <String, dynamic>{
        'lastMessage': '🎤 Voice message',
        'lastMessageTime':
            Timestamp.now(), // Use client timestamp to avoid server clock skew
        'lastSenderId': currentUser.uid,
        'unreadCount.${currentUser.uid}': 0, // Reset sender's unread count
      };

      // Increment unread for ALL participants except sender
      for (final participantId in participants) {
        if (participantId != currentUser.uid) {
          updateData['unreadCount.$participantId'] = FieldValue.increment(1);
        }
      }

      batch.update(
        _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId),
        updateData,
      );

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> sendAudioWithUpload({
    required String chatId,
    required File audioFile,
    required int audioDuration,
  }) async {
    try {
      //  upload audio first
      final audioUrl = await uploadAudio(audioFile, chatId);
      if (audioUrl.isEmpty) {
        return 'Failed to upload audio';
      }

      // send audio message
      return await sendAudioMessage(chatId, audioUrl, audioDuration);
    } catch (e) {
      return e.toString();
    }
  }

  // -----------CALL HISTORY-----------
  Future<String> addCallHistory({
    required String chatId,
    required bool isVideoCall,
    required String callStatus,
    int? duration,
  }) async {
    try {
      final currenUser = _auth.currentUser!;
      final messageId = _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc()
          .id;
      final batch = _firestore.batch();

      // Create call history message
      batch.set(
        _firestore
            .collection(FirestoreConstants.messagesCollection)
            .doc(messageId),
        {
          'messageId': messageId,
          'chatId': chatId,
          'senderId': currenUser.uid,
          'senderName': currenUser.displayName ?? 'user',
          'message': isVideoCall ? 'Video call' : 'Audio Call',
          'timestamp': FieldValue.serverTimestamp(),
          'type': 'call',
          'readBy': {},
          'callType': isVideoCall ? 'video' : 'audio',
          'callStatus': callStatus,
          'callDuration': duration ?? 0,
        },
      );

      // Update chat with last message
      final chatDoc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .get();
      if (!chatDoc.exists) return 'Chat not found';

      final chatData = chatDoc.data()!;
      final participants = List<String>.from(chatData['participants']);
      final otherUserId = participants.firstWhere(
        (id) => id != currenUser.uid,
        orElse: () => '',
      );

      // Restore chat for other user if they deleted it
      final deletedBy = List<String>.from(chatData['deletedBy'] ?? []);
      if (otherUserId.isNotEmpty && deletedBy.contains(otherUserId)) {
        await _firestore
            .collection(FirestoreConstants.chatsCollection)
            .doc(chatId)
            .update({
              'deletedBy': FieldValue.arrayRemove([otherUserId]),
            });
      }

      if (otherUserId.isNotEmpty) {
        batch.update(
          _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId),
          {
            'lastMessage': isVideoCall ? '📹 Video call' : '📞 Audio call',
            'lastMessageTime': FieldValue.serverTimestamp(),
            'lastSenderId': currenUser.uid,
            'unreadCount.$otherUserId': FieldValue.increment(1),
            'unreadCount.${currenUser.uid}': 0,
          },
        );
      }

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // -----------MARK MESSAGE AS READ-----------
  Future<void> markMessagesAsRead(String chatId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid.isEmpty) return;
    print('📖 markMessagesAsRead: chatId=$chatId, userId=${currentUser.uid}');
    try {
      final batch = _firestore.batch();

      // reset unread count first
      final chatRef = _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId);
      batch.update(chatRef, {'unreadCount.${currentUser.uid}': 0});

      // then update individual messages
      final messagesQuery = await _firestore
          .collection(FirestoreConstants.messagesCollection)
          .where('chatId', isEqualTo: chatId)
          .get();

      // Filter messages from other users in code to avoid needing a composite index
      final messagesToUpdate = messagesQuery.docs.where((doc) {
        final data = doc.data();
        return data['senderId'] != currentUser.uid;
      }).toList();

      for (var doc in messagesToUpdate) {
        batch.update(doc.reference, {
          'readBy.${currentUser.uid}': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      // clear all caches
      _chatsCache.clear();
    } catch (e) {}
  }

  // -----------TYPING INDICATOR-----------
  Stream<Map<String, bool>> getTypingStatus(String chatId) {
    return _firestore
        .collection(FirestoreConstants.chatsCollection)
        .doc(chatId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return <String, bool>{};

          final data = doc.data() ?? {};
          final typing = data['typing'] as Map<String, dynamic>? ?? {};
          final typingTimestamp =
              data['typingTimestamp'] as Map<String, dynamic>? ?? {};

          final result = <String, bool>{};
          final now = DateTime.now();
          typing.forEach((userId, isTyping) {
            if (userId != _auth.currentUser!.uid) {
              // check if typing status is recent (within 5 seconds)

              final timestamp = typingTimestamp[userId];
              if (timestamp != null && isTyping == true) {
                final typingTime = timestamp is Timestamp
                    ? timestamp.toDate()
                    : DateTime.now();
                if ((now.difference(typingTime)).inSeconds < 5) {
                  result[userId] = true;
                }
              }
            }
          });
          return result;
        });
  }

  Future<void> setTypingStatus(String chatId, bool isTyping) async {
    if (_auth.currentUser!.uid.isEmpty) return;

    try {
      print(
        '🔤 setTypingStatus: chatId=$chatId, isTyping=$isTyping, userId=${_auth.currentUser!.uid}',
      );
      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .update({
            'typing.${_auth.currentUser!.uid}': isTyping,
            'typingTimestamp.${_auth.currentUser!.uid}':
                FieldValue.serverTimestamp(),
          });
      print('✅ Typing status updated');

      // only set cleanup timer when stopping typing
      if (!isTyping) {
        Future.delayed(Duration(seconds: 1), () async {
          await _firestore
              .collection(FirestoreConstants.chatsCollection)
              .doc(chatId)
              .update({'typing.${_auth.currentUser!.uid}': false});
        });
      }
    } catch (e) {
      print('Error setting typing status: $e');
    }
  }

  // -----------GROUP CHAT-----------
  Future<String> createGroupChat(
    String groupName,
    List<String> userIds,
    File? groupPhoto,
  ) async {
    try {
      print('🔵 Creating group: $groupName with ${userIds.length} members');
      final currentUser = _auth.currentUser!;
      final allParticipants = [...userIds, currentUser.uid];
      final chatId = const Uuid().v4();

      String? photoUrl;
      if (groupPhoto != null) {
        print('📸 Uploading group photo...');
        photoUrl = await uploadImage(groupPhoto, chatId);
        print('✅ Photo uploaded: $photoUrl');
      }

      print('💾 Creating Firestore document...');
      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .set({
            'chatId': chatId,
            'participants': allParticipants,
            'lastMessage': 'Group created',
            'lastMessageTime': FieldValue.serverTimestamp(),
            'lastSenderId': currentUser.uid,
            'unreadCount': {
              for (var id in allParticipants)
                id: (id == currentUser.uid ? 0 : 1),
            },
            'deletedBy': [],
            'deletedAt': {},
            'createdAt': FieldValue.serverTimestamp(),
            'isGroup': true,
            'groupName': groupName,
            'groupPhoto': photoUrl,
            'admins': [currentUser.uid],
          });

      print('📨 Sending system message...');
      // Send system message
      await sendSystemMessage(
        chatId,
        '${currentUser.displayName} created the group "$groupName"',
      );

      print('✅ Group created successfully: $chatId');
      return chatId;
    } catch (e) {
      print('❌ Error creating group chat: $e');
      return '';
    }
  }

  Future<String> updateGroupInfo(
    String chatId, {
    String? groupName,
    File? groupPhoto,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (groupName != null) updates['groupName'] = groupName;

      if (groupPhoto != null) {
        final photoUrl = await uploadImage(groupPhoto, chatId);
        if (photoUrl.isNotEmpty) updates['groupPhoto'] = photoUrl;
      }

      if (updates.isNotEmpty) {
        await _firestore
            .collection(FirestoreConstants.chatsCollection)
            .doc(chatId)
            .update(updates);

        final currentUser = _auth.currentUser!;
        if (groupName != null) {
          await sendSystemMessage(
            chatId,
            '${currentUser.displayName} changed group name to "$groupName"',
          );
        }
        if (groupPhoto != null) {
          await sendSystemMessage(
            chatId,
            '${currentUser.displayName} changed group photo',
          );
        }
      }

      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> addMembers(String chatId, List<String> newMemberIds) async {
    try {
      final chatDoc = await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .get();

      if (!chatDoc.exists) return 'Chat not found';

      final currentParticipants = List<String>.from(
        chatDoc.data()?['participants'] ?? [],
      );
      final updatedParticipants = {
        ...currentParticipants,
        ...newMemberIds,
      }.toList();

      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .update({'participants': updatedParticipants});

      final currentUser = _auth.currentUser!;
      // For simplicity, just say "Members added" or list names if possible.
      // Ideally we should fetch names, but let's keep it simple for now.
      await sendSystemMessage(
        chatId,
        '${currentUser.displayName} added ${newMemberIds.length} members',
      );

      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> removeMember(String chatId, String memberId) async {
    try {
      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .update({
            'participants': FieldValue.arrayRemove([memberId]),
            'admins': FieldValue.arrayRemove([
              memberId,
            ]), // Remove from admins if they were one
          });

      final currentUser = _auth.currentUser!;
      // Ideally fetch member name to say "Removed X"
      await sendSystemMessage(
        chatId,
        '${currentUser.displayName} removed a member',
      );

      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> leaveGroup(String chatId) async {
    try {
      final currentUser = _auth.currentUser!;
      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .update({
            'participants': FieldValue.arrayRemove([currentUser.uid]),
            'admins': FieldValue.arrayRemove([currentUser.uid]),
          });

      await sendSystemMessage(
        chatId,
        '${currentUser.displayName} left the group',
      );

      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> sendSystemMessage(String chatId, String text) async {
    try {
      final messageId = _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc()
          .id;

      await _firestore
          .collection(FirestoreConstants.messagesCollection)
          .doc(messageId)
          .set({
            'messageId': messageId,
            'chatId': chatId,
            'senderId': 'system',
            'senderName': 'System',
            'message': text,
            'timestamp': FieldValue.serverTimestamp(),
            'type': 'system',
            'readBy': {},
          });

      // Update last message in chat
      await _firestore
          .collection(FirestoreConstants.chatsCollection)
          .doc(chatId)
          .update({
            'lastMessage': text,
            'lastMessageTime': FieldValue.serverTimestamp(),
            'lastSenderId': 'system',
          });
    } catch (e) {
      print('Error sending system message: $e');
    }
  }
}
