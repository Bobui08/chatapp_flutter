import 'package:chatapp_flutter/features/chat/providers/user_profile_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/add_story_screen.dart';
import 'package:chatapp_flutter/utils/dashed_circle_border.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddStoryButton extends ConsumerWidget {
  final List myStories;

  const AddStoryButton({super.key, required this.myStories});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(userProfileProvider);
    final userPhotoUrl = profileState.photoURL;
    final userName =
        profileState.name ??
        FirebaseAuth.instance.currentUser?.displayName ??
        'User';

    return GestureDetector(
      onTap: () {
        NavigationHelper.push(context, AddStoryScreen());
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              painter: DashedCircleBorder(
                color: Colors.grey[400]!,
                strokeWidth: 2,
                dashWidth: 5,
                dashSpace: 3,
              ),
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: myStories.isEmpty
                    ? Icon(Icons.add, size: 30, color: Colors.grey[600])
                    : Stack(
                        children: [
                          ClipOval(
                            child: userPhotoUrl != null
                                ? Image.network(
                                    userPhotoUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.blue[200],
                                    child: Center(
                                      child: Text(
                                        userName.isNotEmpty
                                            ? userName
                                                  .substring(0, 1)
                                                  .toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.add,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Your Story',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
