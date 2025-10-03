import 'package:cloud_firestore/cloud_firestore.dart';

class MessageRequestModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String senderName;
  final String senderEmail;
  final String status;
  final DateTime createdAt;
  final String photoURL;

  MessageRequestModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.senderName,
    required this.senderEmail,
    required this.status,
    required this.createdAt,
    required this.photoURL,
  });

  factory MessageRequestModel.fromMap(Map<String, dynamic> data) {
    return MessageRequestModel(
      id: data['id'],
      senderId: data['senderId'],
      receiverId: data['receiverId'],
      senderName: data['senderName'],
      senderEmail: data['senderEmail'],
      status: data['status'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] is Timestamp
                ? (data['createdAt'] as Timestamp).toDate()
                : DateTime.now())
          : DateTime.now(),
      photoURL: data['photoURL'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'senderName': senderName,
      'senderEmail': senderEmail,
      'status': status,
      'createdAt': createdAt,
      'photoURL': photoURL,
    };
  }
}
