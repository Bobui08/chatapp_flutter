import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FacebookSignInService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FacebookAuth _facebookAuth = FacebookAuth.instance;

  /// Sign in with Facebook
  static Future<UserCredential?> signInWithFacebook() async {
    try {
      final LoginResult loginResult = await _facebookAuth.login(
        permissions: ['email', 'public_profile'],
      );

      if (loginResult.status == LoginStatus.cancelled) {
        throw FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Sign in aborted by user',
        );
      }

      if (loginResult.status == LoginStatus.failed) {
        throw FirebaseAuthException(
          code: 'ERROR_FACEBOOK_LOGIN_FAILED',
          message: loginResult.message ?? 'Facebook login failed',
        );
      }

      // Get the access token
      final AccessToken? accessToken = loginResult.accessToken;

      if (accessToken == null) {
        throw FirebaseAuthException(
          code: 'ERROR_MISSING_TOKEN',
          message: 'Missing Facebook Access Token',
        );
      }

      // Create a credential from the access token
      final OAuthCredential facebookAuthCredential =
          FacebookAuthProvider.credential(accessToken.tokenString);

      // Sign in to Firebase with the Facebook credentials
      final UserCredential userCredential = await _auth.signInWithCredential(
        facebookAuthCredential,
      );
      final User? user = userCredential.user;

      if (user != null) {
        final userData = await _facebookAuth.getUserData();

        final userDoc = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid);
        final docSnapshot = await userDoc.get();

        if (!docSnapshot.exists) {
          await userDoc.set({
            'uid': user.uid,
            'name': user.displayName ?? userData['name'] ?? '',
            'email': user.email ?? userData['email'] ?? '',
            'photoURL':
                user.photoURL ?? userData['picture']?['data']?['url'] ?? '',
            'provider': 'facebook',
            'isOnline': true,
            'lastSeen': FieldValue.serverTimestamp(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          await userDoc.update({
            'isOnline': true,
            'lastSeen': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        throw FirebaseAuthException(
          code: e.code,
          message: e.message,
          email: e.email,
          credential: e.credential,
        );
      }

      rethrow;
    } catch (e) {
      throw FirebaseAuthException(
        code: 'ERROR_UNKNOWN',
        message: 'An unknown error occurred: $e',
      );
    }
  }

  /// Link Facebook credential to currently signed-in user
  static Future<UserCredential> linkFacebookCredential(
    AuthCredential credential,
  ) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw FirebaseAuthException(
        code: 'NO_CURRENT_USER',
        message: 'No user is currently signed in',
      );
    }

    return await currentUser.linkWithCredential(credential);
  }

  static Future<void> signOut() async {
    try {
      await _facebookAuth.logOut();
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Get current Facebook access token
  static Future<AccessToken?> getCurrentAccessToken() async {
    try {
      return await _facebookAuth.accessToken;
    } catch (e) {
      return null;
    }
  }
}
