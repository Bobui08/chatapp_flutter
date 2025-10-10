import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

/// Widget for message input bar with text field, send button, image picker, and mic button
class MessageInputBar extends StatelessWidget {
  final TextEditingController messageController;
  final FocusNode textFieldFocusNode;
  final bool isUploadingImage;
  final bool isUploadingAudio;
  final VoidCallback onSendMessage;
  final VoidCallback onShowImageOptions;
  final VoidCallback onStartRecording;
  final Function(String) onTextChanged;
  final VoidCallback onTextFieldTap;

  const MessageInputBar({
    super.key,
    required this.messageController,
    required this.textFieldFocusNode,
    required this.isUploadingImage,
    required this.isUploadingAudio,
    required this.onSendMessage,
    required this.onShowImageOptions,
    required this.onStartRecording,
    required this.onTextChanged,
    required this.onTextFieldTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Microphone button - tap to start recording
        IconButton(
          onPressed: isUploadingAudio ? null : onStartRecording,
          icon: Icon(
            Icons.mic,
            color: isUploadingAudio ? Colors.grey : Colors.blue,
            size: 28,
          ),
        ),
        // image picker button
        IconButton(
          onPressed: isUploadingImage ? null : onShowImageOptions,
          icon: Icon(
            Ionicons.image,
            size: 30,
            color: isUploadingImage ? Colors.grey : Colors.blue,
          ),
        ),
        // text field
        Expanded(
          child: TextField(
            controller: messageController,
            focusNode: textFieldFocusNode,
            decoration: InputDecoration(
              hintText: "Type a message...",
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(25),
              ),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
            ),
            maxLength: null,
            onSubmitted: (value) => onSendMessage(),
            onChanged: onTextChanged,
            onTap: onTextFieldTap,
          ),
        ),
        const SizedBox(width: 8),
        // Send button - always visible on the right
        FloatingActionButton(
          onPressed: isUploadingImage ? null : onSendMessage,
          mini: true,
          elevation: 0,
          backgroundColor: Colors.grey.shade300,
          shape: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: isUploadingImage
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Ionicons.send,
                    color: Colors.blueAccent,
                    size: 23,
                  ),
          ),
        ),
      ],
    );
  }
}

