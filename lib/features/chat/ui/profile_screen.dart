import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/common/ui/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/features/auth/services/google_auth_service.dart';
import 'package:chatapp_flutter/features/auth/ui/login_screen.dart';
import 'package:chatapp_flutter/features/chat/providers/user_list_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_profile_provider.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? lastUserId;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final profileNotifier = ref.read(userProfileProvider.notifier);
    final currentUser = FirebaseAuth.instance.currentUser;

    // check if user has changed and refresh data if needed
    if (currentUser?.uid != lastUserId) {
      lastUserId = currentUser?.uid;
      // use addPostCallBack to avoid calling setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          profileNotifier.refreshUserData();
        }
      });
    }

    if (profile.isLoading!) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Profile", style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: () => profileNotifier.refreshUserData(),
            tooltip: "Refresh Profile",
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 20),
              Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: profile.photoURL != null
                        ? NetworkImage(profile.photoURL!)
                        : null,
                    child: profile.photoURL == null
                        ? Icon(Icons.person, size: 30)
                        : null,
                  ),
                  Positioned(
                    bottom: 5,
                    right: 8,
                    child: GestureDetector(
                      onTap: () async {
                        final success = await profileNotifier
                            .updateprofilePicture();
                        if (success && context.mounted) {
                          showAppSnackbar(
                            context: context,
                            type: SnackbarType.success,
                            description: "Profile Picture Updated",
                          );
                        } else if (!success && context.mounted) {
                          showAppSnackbar(
                            context: context,
                            type: SnackbarType.error,
                            description:
                                "Failed to upload image. Please check Supabase Storage configuration.",
                          );
                        }
                      },
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: Colors.black,
                        child: Icon(
                          Icons.camera_alt,
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (profile.isUpLoading!)
                    Positioned.fill(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
              SizedBox(height: 5),
              Text(
                profile.name ?? 'No Name',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                profile.email ?? 'No Email',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              Text(
                "Joined ${profile.createdAt != null ? DateFormat('MMM d, y').format(profile.createdAt!) : 'Joined date not available '}",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              SizedBox(height: 20),
              MaterialButton(
                color: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onPressed: () async {
                  //  show dialog
                  final shouldLogout = await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("Logout"),
                      content: Text("Are you sure you want to logout?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text("Logout"),
                        ),
                      ],
                    ),
                  );
                  if (shouldLogout) {
                    await FirebaseServices.signOut();
                    // invalidate all provider
                    ref.invalidate(userProfileProvider);
                    ref.invalidate(usersProvider);
                    ref.invalidate(requestsProvider);
                    ref.invalidate(userListProvider);
                    ref.invalidate(filteredUsersProvider);
                    ref.invalidate(searchQueryProvider);
                    ref.invalidate(chatsProvider);
                    if (context.mounted) {
                      NavigationHelper.pushReplacement(
                        context,
                        UserLoginScreen(),
                      );
                    }
                  }
                },
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.exit_to_app, color: Colors.white),
                      SizedBox(width: 5),
                      Text(
                        "Logout",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
