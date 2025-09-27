import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<UserModel?> getOtherUser(List<String> participants) async {
  if (participants.length != 2) return null;
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final otherUserId = participants.firstWhere((id) => id != currentUserId);
  final userDoc = await FirebaseFirestore.instance
      .collection('users')
      .doc(otherUserId)
      .get();
  return UserModel.fromMap(userDoc.data()!);
}
