import 'package:chatapp_flutter/models/message_model.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/audio_recording_bar.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/image_picker_handler.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/message_input_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Wrapper widget that manages the input bar and audio recording bar
class ChatInputWrapper extends ConsumerStatefulWidget {
  final String chatId;
  final TextEditingController messageController;
  final FocusNode textFieldFocusNode;
  final ScrollController scrollController;
  final ValueNotifier<List<MessageModel>> pendingMessages;
  final bool isUploadingImage;
  final VoidCallback onSendMessage;
  final ImagePickerHandler imagePickerHandler;
  final Function(String) onTextChanged;
  final VoidCallback onTextFieldTap;

  const ChatInputWrapper({
    super.key,
    required this.chatId,
    required this.messageController,
    required this.textFieldFocusNode,
    required this.scrollController,
    required this.pendingMessages,
    required this.isUploadingImage,
    required this.onSendMessage,
    required this.imagePickerHandler,
    required this.onTextChanged,
    required this.onTextFieldTap,
  });

  @override
  ConsumerState<ChatInputWrapper> createState() => _ChatInputWrapperState();
}

class _ChatInputWrapperState extends ConsumerState<ChatInputWrapper> {
  final GlobalKey<AudioRecordingBarState> _audioRecordingKey =
      GlobalKey<AudioRecordingBarState>();
  bool _isRecording = false;

  void _updateRecordingState(bool isRecording) {
    setState(() {
      _isRecording = isRecording;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 5, right: 10, left: 10, bottom: 15),
      decoration: const BoxDecoration(color: Colors.white),
      child: _isRecording
          ? AudioRecordingBar(
              key: _audioRecordingKey,
              chatId: widget.chatId,
              scrollController: widget.scrollController,
              pendingMessages: widget.pendingMessages,
              onRecordingComplete: () {
                setState(() {
                  _isRecording = false;
                });
              },
            )
          : MessageInputBar(
              chatId: widget.chatId,
              messageController: widget.messageController,
              textFieldFocusNode: widget.textFieldFocusNode,
              isUploadingImage: widget.isUploadingImage,
              isUploadingAudio: false,
              onSendMessage: widget.onSendMessage,
              onShowImageOptions: () =>
                  widget.imagePickerHandler.showImageOptions(),
              onStartRecording: () async {
                setState(() {
                  _isRecording = true;
                });
                // Wait for widget to rebuild and then start recording
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _audioRecordingKey.currentState?.startRecording();
                });
              },
              onTextChanged: widget.onTextChanged,
              onTextFieldTap: widget.onTextFieldTap,
            ),
    );
  }
}
