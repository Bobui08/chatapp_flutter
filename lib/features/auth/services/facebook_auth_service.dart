import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FacebookSignInService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FacebookAuth _facebookAuth = FacebookAuth.instance;

  /// Sign in with Facebook
  static Future<UserCredential?> signInWithFacebook() async {
    try {
      print('Starting Facebook Sign-In...');

      // Trigger the sign-in flow
      final LoginResult loginResult = await _facebookAuth.login(
        permissions: ['email', 'public_profile'],
      );

      // Check if user cancelled the login
      if (loginResult.status == LoginStatus.cancelled) {
        print('User cancelled Facebook Sign-In');
        throw FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Sign in aborted by user',
        );
      }

      // Check if login failed
      if (loginResult.status == LoginStatus.failed) {
        print('Facebook Sign-In failed: ${loginResult.message}');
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

      print('Facebook access token: ${accessToken.tokenString}');

      // Create a credential from the access token
      final OAuthCredential facebookAuthCredential =
          FacebookAuthProvider.credential(accessToken.tokenString);

      // Sign in to Firebase with the Facebook credentials
      final UserCredential userCredential =
          await _auth.signInWithCredential(facebookAuthCredential);
      final User? user = userCredential.user;

      if (user != null) {
        // Get user data from Facebook
        final userData = await _facebookAuth.getUserData();
        print('Facebook user data: $userData');

        final userDoc =
            FirebaseFirestore.instance.collection('users').doc(user.uid);
        final docSnapshot = await userDoc.get();

        if (!docSnapshot.exists) {
          // Create new user document
          await userDoc.set({
            'uid': user.uid,
            'name': user.displayName ?? userData['name'] ?? '',
            'email': user.email ?? userData['email'] ?? '',
            'photoURL': user.photoURL ?? userData['picture']?['data']?['url'] ?? '',
            'provider': 'facebook',
            'isOnline': true,
            'lastSeen': FieldValue.serverTimestamp(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          // Update existing user
          await userDoc.update({
            'isOnline': true,
            'lastSeen': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Error signing in with Facebook: $e');
      throw FirebaseAuthException(
        code: 'ERROR_UNKNOWN',
        message: 'An unknown error occurred: $e',
      );
    }
  }

  /// Sign out from Facebook
  static Future<void> signOut() async {
    try {
      await _facebookAuth.logOut();
      await _auth.signOut();
    } catch (e) {
      print('Error signing out from Facebook: $e');
      rethrow;
    }
  }

  /// Get current Facebook access token
  static Future<AccessToken?> getCurrentAccessToken() async {
    try {
      return await _facebookAuth.accessToken;
    } catch (e) {
      print('Error getting Facebook access token: $e');
      return null;
    }
  }
}

