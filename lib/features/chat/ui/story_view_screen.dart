import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'package:chatapp_flutter/models/story_model.dart';
import 'package:chatapp_flutter/features/chat/providers/story_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatapp_flutter/core/cache/story_media_cache_manager.dart';

class StoryViewScreen extends ConsumerStatefulWidget {
  final UserStories userStories;

  const StoryViewScreen({super.key, required this.userStories});

  @override
  ConsumerState<StoryViewScreen> createState() => _StoryViewScreenState();
}

class _StoryViewScreenState extends ConsumerState<StoryViewScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentIndex = 0;
  Timer? _timer;
  VideoPlayerController? _videoController;
  bool _isImageLoaded = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(vsync: this);

    _loadStory();
  }

  void _loadStory() async {
    final story = widget.userStories.stories[_currentIndex];

    _timer?.cancel();
    _animationController.stop();
    _animationController.reset();
    setState(() {
      _isImageLoaded = false;
    });

    // Dispose old video controller
    _videoController?.dispose();
    _videoController = null;

    // Mark story as viewed
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId != null && !story.isViewedBy(currentUserId)) {
      ref.read(storyServiceProvider).markStoryAsViewed(story.storyId);
    }

    // Initialize video controller if it's a video
    if (story.mediaType == 'video') {
      // Use cache manager to get file (download or retrieve from cache)
      final file = await StoryMediaCacheManager().getSingleFile(story.mediaUrl);

      _videoController = VideoPlayerController.file(file)
        ..initialize().then((_) {
          if (mounted) {
            setState(() {});
            _videoController!.play();
            _startProgress(); // Start progress after video initialized
          }
        });
    }
  }

  void _startProgress() {
    if (!mounted) return;

    final story = widget.userStories.stories[_currentIndex];

    Duration duration;
    if (story.mediaType == 'video' &&
        _videoController != null &&
        _videoController!.value.isInitialized) {
      duration = _videoController!.value.duration;
    } else {
      duration = const Duration(seconds: 5);
    }

    _animationController.duration = duration;
    _animationController.forward();

    _timer?.cancel();
    _timer = Timer(duration, () {
      _onNext();
    });
  }

  void _onNext() {
    if (_currentIndex < widget.userStories.stories.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _loadStory();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _onPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _loadStory();
    }
  }

  void _onTapDown(TapDownDetails details) {
    _timer?.cancel();
    _animationController.stop();
    if (_videoController != null && _videoController!.value.isInitialized) {
      _videoController!.pause();
    }
  }

  void _onTapUp(TapUpDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;
    final dx = details.globalPosition.dx;

    if (dx < screenWidth / 3) {
      _onPrevious();
    } else if (dx > 2 * screenWidth / 3) {
      _onNext();
    } else {
      _animationController.forward();
      if (_videoController != null && _videoController!.value.isInitialized) {
        _videoController!.play();
      }
      final remaining =
          (_animationController.duration! * (1 - _animationController.value));
      _timer = Timer(remaining, () {
        _onNext();
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    _videoController?.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        child: Stack(
          children: [
            // Story content
            PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              itemCount: widget.userStories.stories.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
                _loadStory();
              },
              itemBuilder: (context, index) {
                final story = widget.userStories.stories[index];
                return _buildStoryContent(story);
              },
            ),

            // Progress indicators
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              right: 8,
              child: Row(
                children: List.generate(
                  widget.userStories.stories.length,
                  (index) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: index == _currentIndex
                                ? _animationController.value
                                : (index < _currentIndex ? 1.0 : 0.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // User info header
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              left: 8,
              right: 8,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: widget.userStories.userPhotoUrl != null
                        ? NetworkImage(widget.userStories.userPhotoUrl!)
                        : null,
                    child: widget.userStories.userPhotoUrl == null
                        ? Text(
                            widget.userStories.userName.isNotEmpty
                                ? widget.userStories.userName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(color: Colors.white),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userStories.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _getTimeAgo(
                            widget.userStories.stories[_currentIndex].createdAt,
                          ),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryContent(StoryModel story) {
    if (story.mediaType == 'video') {
      if (_videoController != null && _videoController!.value.isInitialized) {
        return Center(
          child: AspectRatio(
            aspectRatio: _videoController!.value.aspectRatio,
            child: VideoPlayer(_videoController!),
          ),
        );
      } else {
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      }
    } else {
      // Image with Persistent Disk Cache
      return SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: CachedNetworkImage(
          imageUrl: story.mediaUrl,
          cacheManager: StoryMediaCacheManager(),
          fit: BoxFit.contain,
          placeholder: (context, url) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          },
          imageBuilder: (context, imageProvider) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final storyIndex = widget.userStories.stories.indexOf(story);
              if (mounted && !_isImageLoaded && storyIndex == _currentIndex) {
                setState(() {
                  _isImageLoaded = true;
                });
                _startProgress(); // Start progress NOW that image is ready
              }
            });

            return Image(image: imageProvider, fit: BoxFit.contain);
          },
          errorWidget: (context, url, error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.error_outline, size: 60, color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Failed to load story',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
