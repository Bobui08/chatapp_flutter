import 'dart:async';

import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/models/message_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_app_bar.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_input_wrapper.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_message_list.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/image_picker_handler.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/typing_handler_mixin.dart';
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final UserModel? otherUser;
  const ChatScreen({super.key, required this.chatId, this.otherUser});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with TypingHandlerMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isUploadingImage = false;
  final FocusNode _textFieldFocusNode = FocusNode();

  final ValueNotifier<List<MessageModel>> _pendingMessages = ValueNotifier([]);

  // Image picker handler
  late ImagePickerHandler _imagePickerHandler;

  @override
  String get chatId => widget.chatId;

  @override
  AutoDisposeStateNotifierProvider<dynamic, Map<String, bool>>
  get typingProviderFamily => typingProvider(widget.chatId);

  @override
  void initState() {
    super.initState();
    _textFieldFocusNode.addListener(() {
      if (_textFieldFocusNode.hasFocus) {
        handleTextFieldFocus(_messageController);
      } else {
        handleTextFieldUnfocus();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize image picker handler after dependencies are available
    _imagePickerHandler = ImagePickerHandler(
      context: context,
      ref: ref,
      chatId: widget.chatId,
      scrollController: _scrollController,
      setUploadingState: (isUploading) {
        setState(() {
          _isUploadingImage = isUploading;
        });
      },
    );
  }

  @override
  void handleTextChange(String text) {
    super.handleTextChange(text);
    final localStorage = ref.read(localStorageServiceProvider);
    if (text.trim().isEmpty) {
      localStorage.clearDraft(widget.chatId);
    } else {
      localStorage.saveDraft(widget.chatId, text);
    }
  }

  // send text message
  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;
    _messageController.clear();

    handleTypingStop();

    final chatService = ref.read(chatServiceProvider);
    String currentChatId = widget.chatId;

    if (currentChatId.isEmpty) {
      if (widget.otherUser == null) return;
      final newChatId = await chatService.getOrCreateNewConversation(
        widget.otherUser!.uid!,
      );
      if (newChatId.isNotEmpty) {
        currentChatId = newChatId;
        if (mounted) {
          context.pushReplacement(
            Routes.chat,
            extra: {'chatId': newChatId, 'otherUser': widget.otherUser},
          );
        }
      } else {
        if (mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: "Failed to create conversation",
          );
        }
        return;
      }
    }

    // reset the flag to allow marking as read for response
    final result = await chatService.sendChatMessage(currentChatId, message);

    if (result != 'success') {
      if (context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to send message: $result",
        );
      }
    }

    // auto scroll bottom when new message arrives
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _textFieldFocusNode.dispose();
    _pendingMessages.dispose();
    disposeTypingResources();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(chatProvider(widget.chatId));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: ChatAppBar(chatId: widget.chatId, otherUser: widget.otherUser),
      body: Column(
        children: [
          // messages section
          Expanded(
            child: ChatMessageList(
              chatId: widget.chatId,
              otherUser: widget.otherUser,
              chat: chatAsync.value, // Pass chat object (null if loading/error)
              scrollController: _scrollController,
              pendingMessages: _pendingMessages,
            ),
          ),
          // message input bar
          ChatInputWrapper(
            chatId: widget.chatId,
            messageController: _messageController,
            textFieldFocusNode: _textFieldFocusNode,
            scrollController: _scrollController,
            pendingMessages: _pendingMessages,
            isUploadingImage: _isUploadingImage,
            onSendMessage: _sendMessage,
            imagePickerHandler: _imagePickerHandler,
            onTextChanged: handleTextChange,
            onTextFieldTap: () => handleTextFieldFocus(_messageController),
          ),
        ],
      ),
    );
  }
}
