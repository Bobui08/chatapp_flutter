import 'dart:async';
import 'dart:io';

import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/common/ui/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/call_history.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/message_and_image_display.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/user_chat_profile.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/video_audio_call_button.dart';
import 'package:chatapp_flutter/utils/data_time_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final UserModel otherUser;
  const ChatScreen({super.key, required this.chatId, required this.otherUser});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploadingImage = false;
  final FocusNode _textFieldFocusNode = FocusNode();
  Timer? _typingTimer;
  bool _isCurrentlyTyping = false;
  bool _isTextFieldFocused = false;
  Timer? _typingDebounceTimer;

  @override
  void initState() {
    _textFieldFocusNode.addListener(() {
      if (_textFieldFocusNode.hasFocus) {
        _handleTextFieldFocus();
      } else {
        _handleTextFieldUnfocus();
      }
    });
    super.initState();
  }

  // typing indicator handler
  void _handleTextChange(String text) {
    // cancel previous timer if exists
    _typingDebounceTimer?.cancel();

    if (text.trim().isNotEmpty && _isTextFieldFocused) {
      if (!_isCurrentlyTyping) {
        _isCurrentlyTyping = true;
        ref.read(typingProvider(widget.chatId).notifier).setTyping(true);
      }
      // set timer to store typing after 2 seconds of no typing
      _typingDebounceTimer = Timer(Duration(seconds: 2), () {
        _handleTypingStop();
      });
    } else {
      _handleTypingStop();
    }
  }

  void _handleTypingStart() {
    if (_isCurrentlyTyping) {
      _isCurrentlyTyping = true;
      ref.read(typingProvider(widget.chatId).notifier).setTyping(true);
    }

    // cancel any existing timer
    _typingTimer?.cancel();
  }

  void _handleTypingStop() {
    if (_isCurrentlyTyping) {
      _isCurrentlyTyping = false;
      ref.read(typingProvider(widget.chatId).notifier).setTyping(false);
    }
    _typingTimer?.cancel();
  }

  void _handleTextFieldFocus() {
    _isTextFieldFocused = true;
    if (_messageController.text.trim().isNotEmpty) {
      _handleTypingStart();
    }
  }

  void _handleTextFieldUnfocus() {
    _isTextFieldFocused = false;
    _handleTypingStop();
  }

  // send text message
  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;
    _messageController.clear();

    _handleTypingStop(); // stop typing indicator after sending message

    // reset the flag to allow marking as read for response
    final chatService = ref.read(chatServiceProvider);
    final result = await chatService.sendChatMessage(widget.chatId, message);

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
    WidgetsBinding.instance.addPersistentFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Timer? _readStatusTimer;
  List<String> unreadMessagesIds = [];
  // message read handler
  Future<void> _markAsRead() async {
    _readStatusTimer?.cancel();
    _readStatusTimer = Timer(Duration(milliseconds: 500), () async {
      final chatService = ref.read(chatServiceProvider);
      await chatService.markMessagesAsRead(widget.chatId);
      unreadMessagesIds.clear();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _readStatusTimer?.cancel();
    _textFieldFocusNode.dispose();
    _typingTimer?.cancel();

    if (_isCurrentlyTyping) {
      ref.read(typingProvider(widget.chatId).notifier).setTyping(false);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatService = ref.read(chatServiceProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        forceMaterialTransparency: true,
        backgroundColor: Colors.white,
        title: UserChatProfile(widget: widget),
        actions: [
          // audio call
          actionButton(
            false,
            widget.otherUser.uid!,
            widget.otherUser.name!,
            ref,
            widget.chatId,
          ),
          SizedBox(width: 8),
          // video call
          actionButton(
            true,
            widget.otherUser.uid!,
            widget.otherUser.name!,
            ref,
            widget.chatId,
          ),
          SizedBox(width: 10),
          // popup menu -> unfriend option
          PopupMenuButton(
            onSelected: (value) async {
              if (value == 'unfriend') {
                final result = await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text("Unfriend user"),
                    content: Text(
                      "Are you sure you want to unfriend ${widget.otherUser.name}",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text("Unfriend"),
                      ),
                    ],
                  ),
                );
                if (result == true) {
                  final unfriendResult = await ref
                      .read(chatServiceProvider)
                      .unfriendUser(widget.chatId, widget.otherUser.uid!);

                  if (unfriendResult == 'success' && context.mounted) {
                    showAppSnackbar(
                      context: context,
                      type: SnackbarType.success,
                      description: "Your friendship is disconnect",
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'unfriend', child: Text("Unfriend")),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // messages section
          Expanded(
            child: StreamBuilder(
              stream: chatService.getChatMessages(widget.chatId),
              builder: (context, snapshot) {
                // loading
                if (snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: CircularProgressIndicator());
                // error
                if (snapshot.hasError)
                  return Center(child: Text("Error: ${snapshot.error}"));

                final messages = snapshot.data!;
                if (snapshot.hasData && messages.isNotEmpty) {
                  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
                  final hasUnreadMessages = messages.any(
                    (msg) =>
                        msg.senderId != currentUserId &&
                        !(msg.readBy?.containsKey(currentUserId) ?? false),
                  );
                  if (hasUnreadMessages) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _markAsRead();
                    });
                  }
                }
                // empty chat ui
                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      "No messages yet. Start conversation!",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                //  build message list
                return ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe =
                        message.senderId ==
                        FirebaseAuth.instance.currentUser!.uid;
                    final isSystem = message.type == 'system';
                    final isCall = message.type == 'call';
                    final isMissed = message.callStatus == 'missed';
                    final isVideo = message.callType == 'video';
                    final showDateHeader = shouldShowDateHeader(
                      messages,
                      index,
                    );

                    return Column(
                      children: [
                        // show the date header on message
                        if (showDateHeader)
                          Container(
                            margin: EdgeInsets.symmetric(vertical: 16),

                            child: Row(
                              children: [
                                Expanded(child: Divider()),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    formatDateHeader(message.timestamp),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider()),
                              ],
                            ),
                          ),
                        // message content
                        if (isSystem)
                          Container(
                            margin: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              message.message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          )
                        // display audio and video call history
                        else if (isCall)
                          CallHistory(
                            isMe: isMe,
                            widget: widget,
                            message: message,
                            isMissed: isMissed,
                            isVideo: isVideo,
                          )
                        // display the text message and image
                        else
                          MessageAndImageDisplay(
                            isMe: isMe,
                            widget: widget,
                            message: message,
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          // message input bar
          Container(
            padding: EdgeInsets.only(top: 5, right: 10, left: 10, bottom: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  blurRadius: 4,
                  spreadRadius: 1,
                  offset: Offset(0, -1),
                  color: Colors.grey.withAlpha(100),
                ),
              ],
            ),
            child: Row(
              children: [
                // image picker button
                IconButton(
                  onPressed: _isUploadingImage ? null : _showImageOptions,
                  icon: Icon(
                    Icons.image,
                    size: 30,
                    color: _isUploadingImage ? Colors.grey : Colors.blue,
                  ),
                ),
                // text field
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    focusNode: _textFieldFocusNode,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    maxLength: null,
                    onSubmitted: (value) => _sendMessage(),
                    onChanged: _handleTextChange,
                    onTap: _handleTextFieldFocus,
                  ),
                ),
                SizedBox(width: 8),
                // send button
                FloatingActionButton(
                  onPressed: _isUploadingImage ? null : _sendMessage,
                  mini: true,
                  elevation: 0,
                  backgroundColor: Colors.grey.shade300,
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: _isUploadingImage
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.send, color: Colors.blueAccent, size: 27),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // image handling methods
  // these method is for image picker
  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("Take Photo"),
              onTap: () => {
                Navigator.pop(context),
                _pickImage(ImageSource.camera),
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text("Choose from Gallery"),
              onTap: () => {
                Navigator.pop(context),
                _pickImage(ImageSource.gallery),
              },
            ),
            ListTile(
              leading: Icon(Icons.cancel),
              title: Text("Cancel"),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFIle = await _imagePicker.pickImage(
        source: source,
        maxHeight: 1920,
        maxWidth: 1920,
        imageQuality: 85,
      );
      if (pickedFIle != null) {
        final File imageFile = File(pickedFIle.path);
        // image preview
        await _showImagePreview(imageFile);
      }
    } catch (e) {
      if (mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to pick image: $e",
        );
      }
    }
  }

  // preview image before sending
  Future<void> _showImagePreview(File imageFile) async {
    final TextEditingController captionController = TextEditingController();

    final result = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.all(16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: BoxConstraints(maxHeight: 300),
              child: Image.file(imageFile, fit: BoxFit.contain),
            ),
            SizedBox(height: 16),
            TextField(
              controller: captionController,
              decoration: InputDecoration(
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
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Send"),
          ),
        ],
      ),
    );
    if (result) {
      await _sendImageMessage(imageFile, captionController.text.trim());
    }
  }

  // send image to firestore/storage
  Future<void> _sendImageMessage(File imageFile, String caption) async {
    setState(() {
      _isUploadingImage = true;
    });
    try {
      final chatService = ref.read(chatServiceProvider);
      final result = await chatService.sendImageWithUpload(
        chatId: widget.chatId,
        imageFile: imageFile,
        caption: caption.isEmpty ? null : caption,
      );

      if (result == 'success') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0.0,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      } else {
        if (mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: "Failed to send image: $result",
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to send image: $e",
        );
      }
    } finally {
      setState(() {
        _isUploadingImage = false;
      });
    }
  }
}
