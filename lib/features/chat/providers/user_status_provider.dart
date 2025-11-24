import 'package:chatapp_flutter/core/constants/firebase_constants.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_status_provider.g.dart';

@riverpod
Stream<bool> userStatus(UserStatusRef ref, String uid) {
  final database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: FirebaseConstants.realtimeDatabaseUrl,
  );
  return database
      .ref()
      .child('status')
      .child(uid)
      .child('isOnline')
      .onValue
      .map((event) {
        final value = event.snapshot.value;
        return value is bool ? value : false;
      });
}
