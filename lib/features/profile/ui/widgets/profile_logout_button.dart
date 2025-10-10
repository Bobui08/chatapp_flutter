import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/auth/services/google_auth_service.dart';
import 'package:chatapp_flutter/features/auth/ui/login_screen.dart';
import 'package:chatapp_flutter/features/chat/providers/user_list_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_profile_provider.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileLogoutButton extends ConsumerWidget {
  final dynamic profileNotifier;

  const ProfileLogoutButton({super.key, required this.profileNotifier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.red[400]!, Colors.red[600]!]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            final shouldLogout = await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  "Logout",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                content: Text("Are you sure you want to logout?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(
                      "Cancel",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      "Logout",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
            if (shouldLogout) {
              await FirebaseServices.signOut();
              ref.invalidate(userProfileProvider);
              ref.invalidate(usersProvider);
              ref.invalidate(requestsProvider);
              ref.invalidate(userListProvider);
              ref.invalidate(filteredUsersProvider);
              ref.invalidate(searchQueryProvider);
              ref.invalidate(chatsProvider);
              if (context.mounted) {
                NavigationHelper.pushReplacement(context, UserLoginScreen());
              }
            }
          },
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  "Logout",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
