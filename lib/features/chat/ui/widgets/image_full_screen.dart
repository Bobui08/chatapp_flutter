import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

void showFullScreenImage(
  BuildContext context, {
  required List<String> imageUrls,
  required int initialIndex,
  required String chatId,
}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => FullScreenImageViewer(
        imageUrls: imageUrls,
        initialIndex: initialIndex,
        chatId: chatId,
      ),
    ),
  );
}

class FullScreenImageViewer extends ConsumerStatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  final String chatId;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrls,
    required this.initialIndex,
    required this.chatId,
  });

  @override
  ConsumerState<FullScreenImageViewer> createState() =>
      _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends ConsumerState<FullScreenImageViewer> {
  late PageController _pageController;
  late int _currentIndex;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _nextPage() {
    if (_currentIndex < widget.imageUrls.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _handleEdit() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      final imageUrl = widget.imageUrls[_currentIndex];

      // 1. Get cached file (or download if not cached yet)
      final cacheManager = DefaultCacheManager();
      final fileInfo = await cacheManager.getFileFromCache(imageUrl);

      File tempFile;
      if (fileInfo != null && fileInfo.file.existsSync()) {
        // Use cached file - instant!
        tempFile = fileInfo.file;
      } else {
        // Download and cache (first time only)
        final downloadedFile = await cacheManager.getSingleFile(imageUrl);
        tempFile = downloadedFile;
      }

      if (!mounted) return;
      setState(() {
        _isDownloading = false;
      });

      // 2. Open Editor
      if (mounted) {
        final navigator = Navigator.of(context);
        final scaffoldMessenger = ScaffoldMessenger.of(context);

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProImageEditor.file(
              tempFile,
              callbacks: ProImageEditorCallbacks(
                onImageEditingComplete: (bytes) async {
                  // 3. Save edited image to file
                  final tempDir = await getTemporaryDirectory();
                  final editedFile = File(
                    '${tempDir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg',
                  );
                  await editedFile.writeAsBytes(bytes);

                  // 4. Send edited image
                  final chatService = ref.read(chatServiceProvider);

                  // Show sending indicator
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('Sending edited image...')),
                  );

                  await chatService.sendImageWithUpload(
                    chatId: widget.chatId,
                    imageFile: editedFile,
                  );

                  // Close editor and viewer after sending - return to chat
                  if (mounted) {
                    navigator.pop();
                    navigator.pop();
                  }
                },
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "${_currentIndex + 1} / ${widget.imageUrls.length}",
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          if (_isDownloading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _handleEdit,
              tooltip: 'Edit Image',
            ),
        ],
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          PhotoViewGallery.builder(
            scrollPhysics: const BouncingScrollPhysics(),
            builder: (BuildContext context, int index) {
              return PhotoViewGalleryPageOptions(
                imageProvider: CachedNetworkImageProvider(
                  widget.imageUrls[index],
                ),
                initialScale: PhotoViewComputedScale.contained,
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 2,
                heroAttributes: PhotoViewHeroAttributes(
                  tag: widget.imageUrls[index],
                ),
              );
            },
            itemCount: widget.imageUrls.length,
            loadingBuilder: (context, event) => Center(
              child: CircularProgressIndicator(
                value: event == null
                    ? 0
                    : event.cumulativeBytesLoaded /
                          (event.expectedTotalBytes ?? 1),
                color: Colors.white,
              ),
            ),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            pageController: _pageController,
            onPageChanged: _onPageChanged,
          ),

          // Left Arrow
          if (_currentIndex > 0)
            Positioned(
              left: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: _previousPage,
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 26,
                  ),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(),
                ),
              ),
            ),

          // Right Arrow
          if (_currentIndex < widget.imageUrls.length - 1)
            Positioned(
              right: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: _nextPage,
                  icon: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 26,
                  ),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
