import 'package:chatapp_flutter/features/chat/providers/story_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/story_view_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/add_story_button.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/story_avatar.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
                // Add Story Button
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
