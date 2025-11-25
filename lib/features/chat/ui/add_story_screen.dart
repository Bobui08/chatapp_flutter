import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:chatapp_flutter/features/chat/providers/story_provider.dart';
import 'package:path/path.dart' as path;
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:chatapp_flutter/core/providers/media_compression_provider.dart';
import 'package:path_provider/path_provider.dart';

class AddStoryScreen extends ConsumerStatefulWidget {
  const AddStoryScreen({super.key});

  @override
  ConsumerState<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends ConsumerState<AddStoryScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  String? _mediaType; // 'image' or 'video'
  VideoPlayerController? _videoController;
  bool _isUploading = false;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProImageEditor.file(
              File(image.path),
              callbacks: ProImageEditorCallbacks(
                onImageEditingComplete: (bytes) async {
                  final tempDir = await getTemporaryDirectory();
                  final tempFile = File(
                    '${tempDir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg',
                  );
                  await tempFile.writeAsBytes(bytes);

                  if (mounted) {
                    setState(() {
                      _selectedImage = tempFile;
                      _mediaType = 'image';
                    });
                  }
                },
                onCloseEditor: (mode) {
                  if (mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ),
        );
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  Future<void> _pickMediaFromGallery() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.media,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final extension = path.extension(file.path).toLowerCase();

        // Determine media type based on extension
        String mediaType;
        if (['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(extension)) {
          mediaType = 'image';
        } else if ([
          '.mp4',
          '.mov',
          '.avi',
          '.mkv',
          '.webm',
        ].contains(extension)) {
          mediaType = 'video';
        } else {
          _showError('Unsupported file format');
          return;
        }

        // Dispose old video controller if exists
        _videoController?.dispose();

        if (mediaType == 'image') {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProImageEditor.file(
                  file,
                  callbacks: ProImageEditorCallbacks(
                    onImageEditingComplete: (bytes) async {
                      final tempDir = await getTemporaryDirectory();
                      final tempFile = File(
                        '${tempDir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg',
                      );
                      await tempFile.writeAsBytes(bytes);

                      if (mounted) {
                        setState(() {
                          _selectedImage = tempFile;
                          _mediaType = 'image';
                        });
                      }
                    },
                    onCloseEditor: (mode) {
                      if (mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ),
            );
          }
        } else {
          // Initialize video controller if it's a video
          _videoController = VideoPlayerController.file(file)
            ..initialize().then((_) {
              if (_videoController!.value.duration.inSeconds > 30) {
                _showError(
                  'Video is too long. Please choose a video under 30 seconds.',
                );
                _videoController?.dispose();
                _videoController = null;
                return;
              }

              setState(() {
                _selectedImage = file;
                _mediaType = mediaType;
              });

              _videoController!.play();
              _videoController!.setLooping(true);
            });
        }
      }
    } catch (e) {
      _showError('Failed to pick media: $e');
    }
  }

  String _loadingStatus = 'Uploading story...';

  Future<void> _uploadStory() async {
    if (_selectedImage == null || _mediaType == null) return;

    setState(() {
      _isUploading = true;
      _loadingStatus = 'Compressing media...';
    });

    try {
      final compressionService = ref.read(mediaCompressionServiceProvider);
      File? fileToUpload = _selectedImage;

      // Compress media
      if (_mediaType == 'image') {
        final compressed = await compressionService.compressImage(
          _selectedImage!,
        );
        if (compressed != null) {
          fileToUpload = compressed;
        }
      } else if (_mediaType == 'video') {
        final compressed = await compressionService.compressVideo(
          _selectedImage!,
        );
        if (compressed != null) {
          fileToUpload = compressed;
        }
      }

      if (mounted) {
        setState(() {
          _loadingStatus = 'Uploading story...';
        });
      }

      final supabase = Supabase.instance.client;

      // Generate unique filename with timestamp
      final fileExt = path.extension(fileToUpload!.path);
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}${fileExt.isEmpty ? '.jpg' : fileExt}';
      final filePath = 'stories/$fileName';

      // Upload media to Supabase Storage
      await supabase.storage
          .from('chatapp-stories')
          .upload(
            filePath,
            fileToUpload,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      // Get public URL
      final downloadUrl = supabase.storage
          .from('chatapp-stories')
          .getPublicUrl(filePath);

      // Add story to Firestore with correct media type
      await ref
          .read(storyServiceProvider)
          .addStory(mediaUrl: downloadUrl, mediaType: _mediaType!);

      if (mounted) {
        Navigator.of(context).pop();
        showAppSnackbar(
          context: context,
          type: SnackbarType.success,
          description: 'Story posted successfully!',
        );
      }
    } catch (e) {
      _showError('Failed to upload story: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
      // Clear video cache if needed
      if (_mediaType == 'video') {
        ref.read(mediaCompressionServiceProvider).clearCache();
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: message,
      );
    }
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickMediaFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Add Story', style: TextStyle(color: Colors.white)),
        actions: [
          if (_selectedImage != null && !_isUploading)
            IconButton(
              onPressed: _uploadStory,
              icon: const Icon(Icons.send, color: Colors.blue),
              tooltip: 'Send Story',
            ),
        ],
      ),
      body: _selectedImage == null
          ? _buildSelectImageView()
          : _buildPreviewView(),
    );
  }

  Widget _buildSelectImageView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 100,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 24),
          Text(
            'Add to Your Story',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share a photo or video',
            style: TextStyle(color: Colors.grey[400], fontSize: 16),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildActionButton(
                icon: Icons.photo_camera,
                label: 'Camera',
                onTap: () => _pickImage(ImageSource.camera),
              ),
              const SizedBox(width: 24),
              _buildActionButton(
                icon: Icons.photo_library,
                label: 'Gallery',
                onTap: _pickMediaFromGallery,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[700]!),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.blue),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewView() {
    return Stack(
      children: [
        Center(
          child: _mediaType == 'video' && _videoController != null
              ? _videoController!.value.isInitialized
                    ? AspectRatio(
                        aspectRatio: _videoController!.value.aspectRatio,
                        child: VideoPlayer(_videoController!),
                      )
                    : const CircularProgressIndicator(color: Colors.white)
              : Image.file(_selectedImage!, fit: BoxFit.contain),
        ),
        if (_isUploading)
          Container(
            color: Colors.black54,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    _loadingStatus,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        if (!_isUploading)
          Positioned(
            bottom: 20,
            left: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.grey[800],
              onPressed: _showImageSourceOptions,
              child: const Icon(Icons.refresh, color: Colors.white),
            ),
          ),
        // Play/Pause button for video
        if (_mediaType == 'video' &&
            _videoController != null &&
            _videoController!.value.isInitialized &&
            !_isUploading)
          Center(
            child: IconButton(
              iconSize: 64,
              icon: Icon(
                _videoController!.value.isPlaying
                    ? Icons.pause_circle_outline
                    : Icons.play_circle_outline,
                color: Colors.white.withOpacity(0.7),
              ),
              onPressed: () {
                setState(() {
                  _videoController!.value.isPlaying
                      ? _videoController!.pause()
                      : _videoController!.play();
                });
              },
            ),
          ),
      ],
    );
  }
}
