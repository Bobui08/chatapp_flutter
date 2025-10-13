import 'package:cloud_firestore/cloud_firestore.dart';

class CallHistoryModel {
  final String messageId;
  final String chatId;
  final String senderId;
  final String senderName;
  final DateTime? timestamp;
  final String callType; // 'video' or 'audio'
  final String callStatus; // 'answered', 'cancelled', 'missed'
  final int callDuration; // Duration in seconds

  // Additional info we'll fetch
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserPhotoUrl;
  final bool isOutgoing; // true if current user made the call

  CallHistoryModel({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    this.timestamp,
    required this.callType,
    required this.callStatus,
    required this.callDuration,
    this.otherUserId,
    this.otherUserName,
    this.otherUserPhotoUrl,
    required this.isOutgoing,
  });

  factory CallHistoryModel.fromMap(
    Map<String, dynamic> data,
    String currentUserId,
  ) {
    final senderId = data['senderId'] as String;
    return CallHistoryModel(
      messageId: data['messageId'],
      chatId: data['chatId'],
      senderId: senderId,
      senderName: data['senderName'],
      timestamp: data['timestamp'] != null
          ? (data['timestamp'] as Timestamp).toDate()
          : null,
      callType: data['callType'] ?? 'audio',
      callStatus: data['callStatus'] ?? 'answered',
      callDuration: data['callDuration'] ?? 0,
      isOutgoing: senderId == currentUserId,
    );
  }

  CallHistoryModel copyWith({
    String? otherUserId,
    String? otherUserName,
    String? otherUserPhotoUrl,
  }) {
    return CallHistoryModel(
      messageId: messageId,
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      timestamp: timestamp,
      callType: callType,
      callStatus: callStatus,
      callDuration: callDuration,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserPhotoUrl: otherUserPhotoUrl ?? this.otherUserPhotoUrl,
      isOutgoing: isOutgoing,
    );
  }

  String get formattedDuration {
    if (callDuration == 0) return '0:00';
    final minutes = callDuration ~/ 60;
    final seconds = callDuration % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  bool get isMissed => callStatus == 'missed' || callStatus == 'cancelled';
  bool get isVideoCall => callType == 'video';
}

