import 'dart:io';
import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/gallery_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerHandler {
  final BuildContext context;
  final WidgetRef ref;
  final String chatId;
  final ScrollController scrollController;
  final Function(bool) setUploadingState;
  final Function(List<File>)? onImagesSelected;

  ImagePickerHandler({
    required this.context,
    required this.ref,
    required this.chatId,
    required this.scrollController,
    required this.setUploadingState,
    this.onImagesSelected,
  });

  final ImagePicker _imagePicker = ImagePicker();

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
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _showGalleryPicker();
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

  void _showGalleryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GalleryBottomSheet(
        onSend: (files) {
          if (onImagesSelected != null) {
            onImagesSelected!(files);
          } else {
            _sendMultipleImages(files);
          }
        },
        onBrowse: () {
          Navigator.pop(context);
          pickMultipleImagesFromSystem();
        },
      ),
    );
  }

  /// Pick image from camera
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
        if (onImagesSelected != null) {
          onImagesSelected!([imageFile]);
        } else {
          sendImageMessage(imageFile, null);
        }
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

  /// Pick multiple images from system picker (Browse Files)
  Future<void> pickMultipleImagesFromSystem() async {
    try {
      final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
        maxHeight: 1920,
        maxWidth: 1920,
        imageQuality: 85,
      );

      if (pickedFiles.isNotEmpty) {
        final List<File> imageFiles = pickedFiles
            .map((xFile) => File(xFile.path))
            .toList();

        if (onImagesSelected != null) {
          onImagesSelected!(imageFiles);
        } else {
          _sendMultipleImages(imageFiles);
        }
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to pick images: $e",
        );
      }
    }
  }

  Future<void> _sendMultipleImages(List<File> imageFiles) async {
    if (imageFiles.isEmpty) return;

    setUploadingState(true);
    try {
      final chatService = ref.read(chatServiceProvider);

      // Send all images as a single message
      final result = await chatService.sendImagesWithUpload(
        chatId: chatId,
        imageFiles: imageFiles,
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
            description: "Failed to send images: $result",
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to send images: $e",
        );
      }
    } finally {
      setUploadingState(false);
    }
  }

  /// Send image to firestore/storage
  Future<void> sendImageMessage(File imageFile, String? caption) async {
    setUploadingState(true);
    try {
      final chatService = ref.read(chatServiceProvider);
      final result = await chatService.sendImageWithUpload(
        chatId: chatId,
        imageFile: imageFile,
        caption: caption,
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
