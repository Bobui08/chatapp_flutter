import 'package:chatapp_flutter/core/constants/firebase_constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'presence_service.g.dart';

class PresenceService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: FirebaseConstants.realtimeDatabaseUrl,
  );

  Future<void> configureUserPresence() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final databaseReference = _database.ref();
    final amOnline = databaseReference.child('.info/connected');
    final userStatusDatabaseRef = databaseReference.child('status/${user.uid}');

    amOnline.onValue.listen((event) async {
      final isConnected = event.snapshot.value as bool? ?? false;
      if (!isConnected) {
        return;
      }

      try {
        await userStatusDatabaseRef.onDisconnect().update({
          'isOnline': false,
          'lastSeen': ServerValue.timestamp,
        });

        await userStatusDatabaseRef.update({
          'isOnline': true,
          'lastSeen': ServerValue.timestamp,
        });
      } catch (e) {
        print('PresenceService: Error updating status: $e');
      }
    });
  }

  Future<void> setOffline() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final uid = user.uid;
    final userStatusDatabaseRef = _database.ref('/status/$uid');

    await userStatusDatabaseRef.update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }
}

@riverpod
PresenceService presenceService(Ref ref) {
  return PresenceService();
}
