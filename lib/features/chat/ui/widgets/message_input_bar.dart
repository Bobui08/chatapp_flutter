import 'dart:async';
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';

/// Widget for message input bar with text field, send button, image picker, and mic button
class MessageInputBar extends ConsumerStatefulWidget {
  final String chatId;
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
    required this.chatId,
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
  ConsumerState<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends ConsumerState<MessageInputBar> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _loadDraft() {
    final sharedPrefs = ref.read(localStorageServiceProvider);
    final draft = sharedPrefs.getDraft(widget.chatId);
    if (draft != null && draft.isNotEmpty) {
      widget.messageController.text = draft;
      widget.onTextChanged(draft);
    }
  }

  void _onTextChanged(String value) {
    widget.onTextChanged(value);

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final sharedPrefs = ref.read(localStorageServiceProvider);
      if (value.isEmpty) {
        sharedPrefs.clearDraft(widget.chatId);
      } else {
        sharedPrefs.saveDraft(widget.chatId, value);
      }
    });
  }

  void _onSendMessage() {
    widget.onSendMessage();
    final sharedPrefs = ref.read(localStorageServiceProvider);
    sharedPrefs.clearDraft(widget.chatId);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Microphone button - tap to start recording
        IconButton(
          onPressed: widget.isUploadingAudio ? null : widget.onStartRecording,
          icon: Icon(
            Icons.mic,
            color: widget.isUploadingAudio ? Colors.grey : Colors.blue,
            size: 28,
          ),
        ),
        // image picker button
        IconButton(
          onPressed: widget.isUploadingImage ? null : widget.onShowImageOptions,
          icon: Icon(
            Ionicons.image,
            size: 30,
            color: widget.isUploadingImage ? Colors.grey : Colors.blue,
          ),
        ),
        // text field
        Expanded(
          child: TextField(
            controller: widget.messageController,
            focusNode: widget.textFieldFocusNode,
            onChanged: _onTextChanged,
            onTap: widget.onTextFieldTap,
            decoration: InputDecoration(
              hintText: "Type a message...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
            ),
            minLines: 1,
            maxLines: 5,
          ),
        ),
        const SizedBox(width: 8),
        // Send button - always visible on the right
        FloatingActionButton(
          heroTag: 'send_message_button',
          onPressed: widget.isUploadingImage ? null : _onSendMessage,
          mini: true,
          elevation: 0,
          backgroundColor: Colors.grey.shade300,
          shape: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: widget.isUploadingImage
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Ionicons.send, color: Colors.blueAccent, size: 23),
          ),
        ),
      ],
    );
  }
}
