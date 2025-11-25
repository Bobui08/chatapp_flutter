import 'package:firebase_auth/firebase_auth.dart';

class AccountLinkingService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserCredential> linkCredential(AuthCredential credential) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw FirebaseAuthException(
        code: 'NO_CURRENT_USER',
        message: 'No user is currently signed in',
      );
    }

    return await currentUser.linkWithCredential(credential);
  }

  String getProviderDisplayName(String providerId) {
    switch (providerId) {
      case 'google.com':
        return 'Google';
      case 'facebook.com':
        return 'Facebook';
      case 'password':
        return 'Email/Password';
      default:
        return providerId;
    }
  }

  String? getEmailFromCredential(AuthCredential credential) {
    return null;
  }
}
