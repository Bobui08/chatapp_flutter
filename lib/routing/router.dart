import 'package:chatapp_flutter/features/auth/ui/login_screen.dart';
import 'package:chatapp_flutter/features/auth/ui/signup_screen.dart';
import 'package:chatapp_flutter/features/call/call_screen.dart';
import 'package:chatapp_flutter/models/story_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/ui/add_story_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/request_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/story_view_screen.dart';
import 'package:chatapp_flutter/features/home/app_main_screen.dart';
import 'package:chatapp_flutter/features/profile/ui/other_user_profile_screen.dart';
import 'package:chatapp_flutter/features/qr/ui/my_qr_screen.dart';
import 'package:chatapp_flutter/features/qr/ui/scan_qr_screen.dart';
import 'package:chatapp_flutter/features/group/ui/create_group_screen.dart';
import 'package:chatapp_flutter/features/group/ui/group_info_screen.dart';
import 'package:chatapp_flutter/features/group/ui/add_members_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'routes.dart';

final GoRouter router = GoRouter(
  initialLocation: Routes.main,
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isLoggedIn = user != null;
    final isLoggingIn =
        state.matchedLocation == Routes.login ||
        state.matchedLocation == Routes.signup;

    // If not logged in and not on login/signup page, redirect to login
    if (!isLoggedIn && !isLoggingIn) {
      return Routes.login;
    }

    // If logged in and on login/signup page, redirect to main
    if (isLoggedIn && isLoggingIn) {
      return Routes.main;
    }

    return null; // No redirect needed
  },
  routes: [
    // Auth routes
    GoRoute(
      path: Routes.login,
      name: 'login',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const UserLoginScreen()),
    ),
    GoRoute(
      path: Routes.signup,
      name: 'signup',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const SignupScreen()),
    ),

    // Main app route
    GoRoute(
      path: Routes.main,
      name: 'main',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const AppMainScreen()),
    ),

    // Chat routes
    GoRoute(
      path: Routes.chat,
      name: 'chat',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return MaterialPage(
          key: state.pageKey,
          child: ChatScreen(
            chatId: extra['chatId'] as String,
            otherUser: extra['otherUser'] as UserModel?,
          ),
        );
      },
    ),
    GoRoute(
      path: Routes.request,
      name: 'request',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const RequestScreen()),
    ),
    GoRoute(
      path: Routes.storyView,
      name: 'storyView',
      pageBuilder: (context, state) {
        final userStories = state.extra as UserStories;
        return MaterialPage(
          key: state.pageKey,
          child: StoryViewScreen(userStories: userStories),
        );
      },
    ),
    GoRoute(
      path: Routes.addStory,
      name: 'addStory',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const AddStoryScreen()),
    ),

    // QR routes
    GoRoute(
      path: Routes.myQR,
      name: 'myQR',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const MyQRScreen()),
    ),
    GoRoute(
      path: Routes.scanQR,
      name: 'scanQR',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const ScanQRScreen()),
    ),

    // Profile routes
    GoRoute(
      path: Routes.otherUserProfile,
      name: 'otherUserProfile',
      pageBuilder: (context, state) {
        final userId = state.extra as String;
        return MaterialPage(
          key: state.pageKey,
          child: OtherUserProfileScreen(userId: userId),
        );
      },
    ),

    // Call route
    GoRoute(
      path: Routes.call,
      name: 'call',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return MaterialPage(
          key: state.pageKey,
          child: CallScreen(
            meetingId: extra['meetingId'] as String,
            userName: extra['userName'] as String,
            isVideoCall: extra['isVideoCall'] as bool? ?? true,
          ),
        );
      },
    ),

    // Group routes
    GoRoute(
      path: Routes.createGroup,
      name: 'createGroup',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const CreateGroupScreen()),
    ),
    GoRoute(
      path: Routes.groupInfo,
      name: 'groupInfo',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return MaterialPage(
          key: state.pageKey,
          child: GroupInfoScreen(chatId: extra['chatId'] as String),
        );
      },
    ),
    GoRoute(
      path: Routes.addMembers,
      name: 'addMembers',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return MaterialPage(
          key: state.pageKey,
          child: AddMembersScreen(
            chatId: extra['chatId'] as String,
            existingMemberIds: extra['existingMemberIds'] as List<String>,
          ),
        );
      },
    ),
  ],
);
