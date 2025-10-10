import 'dart:io';
import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/common/ui/widgets/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Handler for image picking and sending functionality
class ImagePickerHandler {
  final BuildContext context;
  final WidgetRef ref;
  final String chatId;
  final ScrollController scrollController;
  final Function(bool) setUploadingState;

  ImagePickerHandler({
    required this.context,
    required this.ref,
    required this.chatId,
    required this.scrollController,
    required this.setUploadingState,
  });

  final ImagePicker _imagePicker = ImagePicker();

  /// Show image source options (camera or gallery)
  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Take Photo"),
              onTap: () => {
                Navigator.pop(context),
                pickImage(ImageSource.camera),
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Choose from Gallery"),
              onTap: () => {
                Navigator.pop(context),
                pickImage(ImageSource.gallery),
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel),
              title: const Text("Cancel"),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Pick image from camera or gallery
  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxHeight: 1920,
        maxWidth: 1920,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        final File imageFile = File(pickedFile.path);
        // image preview
        await _showImagePreview(imageFile);
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to pick image: $e",
        );
      }
    }
  }

  /// Preview image before sending
  Future<void> _showImagePreview(File imageFile) async {
    final TextEditingController captionController = TextEditingController();

    final result = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              child: Image.file(imageFile, fit: BoxFit.contain),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: captionController,
              decoration: const InputDecoration(
                hintText: "Add a caption (optional)",
                border: OutlineInputBorder(),
              ),
              maxLength: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Send"),
          ),
        ],
      ),
    );
    if (result == true) {
      await sendImageMessage(imageFile, captionController.text.trim());
    }
  }

  /// Send image to firestore/storage
  Future<void> sendImageMessage(File imageFile, String caption) async {
    setUploadingState(true);
    try {
      final chatService = ref.read(chatServiceProvider);
      final result = await chatService.sendImageWithUpload(
        chatId: chatId,
        imageFile: imageFile,
        caption: caption.isEmpty ? null : caption,
      );

      if (result == 'success') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scrollController.hasClients) {
            scrollController.animateTo(
              0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      } else {
        if (context.mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: "Failed to send image: $result",
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to send image: $e",
        );
      }
    } finally {
      setUploadingState(false);
    }
  }
}

