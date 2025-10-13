import 'package:chatapp_flutter/features/chat/providers/story_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_profile_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/add_story_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/story_view_screen.dart';
import 'package:chatapp_flutter/utils/dashed_circle_border.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Horizontal stories section with add story button
class StoriesSection extends ConsumerWidget {
  const StoriesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(storiesProvider);
    final myStoriesAsync = ref.watch(myStoriesProvider);

    return Container(
      color: Colors.white,
      height: 100,
      child: storiesAsync.when(
        data: (stories) {
          final myStories = myStoriesAsync.value ?? [];

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: 1 + stories.length, // +1 for add story button
            itemBuilder: (context, index) {
              if (index == 0) {
                return AddStoryButton(myStories: myStories);
              }

              final userStory = stories[index - 1];
              final currentUserId = FirebaseAuth.instance.currentUser!.uid;
              final hasUnviewed = userStory.hasUnviewedStories(currentUserId);

              return StoryAvatar(
                userName: userStory.userName,
                photoUrl: userStory.userPhotoUrl,
                hasUnviewed: hasUnviewed,
                onTap: () {
                  NavigationHelper.push(
                    context,
                    StoryViewScreen(userStories: userStory),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const SizedBox(),
      ),
    );
  }
}

/// Add story button widget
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

/// Story avatar widget with gradient border for unviewed stories
class StoryAvatar extends StatelessWidget {
  final String userName;
  final String? photoUrl;
  final bool hasUnviewed;
  final VoidCallback onTap;

  const StoryAvatar({
    super.key,
    required this.userName,
    this.photoUrl,
    required this.hasUnviewed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: hasUnviewed
                    ? const LinearGradient(
                        colors: [Colors.purple, Colors.pink, Colors.orange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                border: !hasUnviewed
                    ? Border.all(color: Colors.grey[300]!, width: 2)
                    : null,
              ),
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ClipOval(
                  child: photoUrl != null
                      ? Image.network(
                          photoUrl!,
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
                                  ? userName.substring(0, 1).toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 70,
              child: Text(
                userName,
                style: const TextStyle(fontSize: 12, color: Colors.black87),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
