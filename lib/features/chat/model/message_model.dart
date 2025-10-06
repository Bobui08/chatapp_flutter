import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String messageId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime? timestamp;
  final String type;
  final Map<String, DateTime>? readBy;
  final String? imageUrl;
  final String? callType;
  final String? callStatus;
  final int? callDuration; // Duration in seconds
  final String? audioUrl; // URL for audio messages
  final int? audioDuration; // Audio duration in seconds

  MessageModel({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.message,
    this.timestamp,
    required this.type,
    this.readBy,
    this.imageUrl,
    this.callType,
    this.callStatus,
    this.callDuration,
    this.audioUrl,
    this.audioDuration,
  });

  factory MessageModel.fromMap(Map<String, dynamic> data) {
    return MessageModel(
      messageId: data['messageId'],
      senderId: data['senderId'],
      senderName: data['senderName'],
      message: data['message'],
      timestamp: data['timestamp'] != null
          ? (data['timestamp'] as Timestamp).toDate()
          : null,
      type: data['type'],
      readBy: data['readBy'] != null && (data['readBy'] as Map).isNotEmpty
          ? (data['readBy'] as Map<String, dynamic>).map(
              (key, value) => MapEntry(
                key,
                value is Timestamp ? value.toDate() : DateTime.now(),
              ),
            )
          : null,
      imageUrl: data['imageUrl'],
      callType: data['callType'],
      callStatus: data['callStatus'],
      callDuration: data['callDuration'],
      audioUrl: data['audioUrl'],
      audioDuration: data['audioDuration'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'timestamp': timestamp,
      'type': type,
      'readBy': readBy,
      'imageUrl': imageUrl,
      'callType': callType,
      'callStatus': callStatus,
      'callDuration': callDuration,
      'audioUrl': audioUrl,
      'audioDuration': audioDuration,
    };
  }
}
