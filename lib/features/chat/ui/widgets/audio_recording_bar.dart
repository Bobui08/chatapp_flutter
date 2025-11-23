import 'dart:async';
import 'dart:io';
import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/models/message_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Widget for audio recording functionality
class AudioRecordingBar extends ConsumerStatefulWidget {
  final String chatId;
  final ScrollController scrollController;
  final ValueNotifier<List<MessageModel>> pendingMessages;
  final VoidCallback? onRecordingComplete;

  const AudioRecordingBar({
    super.key,
    required this.chatId,
    required this.scrollController,
    required this.pendingMessages,
    this.onRecordingComplete,
  });

  @override
  ConsumerState<AudioRecordingBar> createState() => AudioRecordingBarState();
}

class AudioRecordingBarState extends ConsumerState<AudioRecordingBar> {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final ValueNotifier<bool> _isRecording = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isUploadingAudio = ValueNotifier<bool>(false);
  String? _recordingPath;
  Timer? _recordingTimer;
  final ValueNotifier<int> _recordingDuration = ValueNotifier<int>(0);

  @override
  void dispose() {
    _audioRecorder.dispose();
    _recordingTimer?.cancel();
    _recordingDuration.dispose();
    _isRecording.dispose();
    _isUploadingAudio.dispose();
    super.dispose();
  }

  // Helper method to format recording duration
  String _formatRecordingDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  // Audio recording methods
  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final Directory appDocDir = await getApplicationDocumentsDirectory();
        final String filePath =
            '${appDocDir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: filePath,
        );

        // Only update state variables, no setState to avoid rebuilding entire screen
        _isRecording.value = true;
        _recordingPath = filePath;
        _recordingDuration.value = 0;

        // Start timer to track recording duration
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          _recordingDuration.value++;
        });
      } else {
        if (mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: "Microphone permission denied",
          );
        }
      }
    } catch (e) {
      debugPrint('Error starting recording: $e');
      if (mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to start recording: $e",
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _audioRecorder.stop();
      _recordingTimer?.cancel();
      // Don't send automatically, just stop recording
      // User will tap send button to send
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      if (mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to stop recording: $e",
        );
      }
    }
  }

  Future<void> _sendRecording() async {
    if (_recordingPath != null && _recordingPath!.isNotEmpty) {
      // Stop recording first if still recording
      if (_isRecording.value) {
        await _audioRecorder.stop();
        _recordingTimer?.cancel();
      }

      await _sendAudioMessage(_recordingPath!);
      _isRecording.value = false;
      _recordingPath = null;
    }
  }

  void _cancelRecording() async {
    try {
      await _audioRecorder.stop();
      _recordingTimer?.cancel();

      // Delete the recording file
      if (_recordingPath != null) {
        try {
          await File(_recordingPath!).delete();
        } catch (e) {
          debugPrint('Error deleting recording file: $e');
        }
      }

      _isRecording.value = false;
      _recordingDuration.value = 0;
      _recordingPath = null;

      // Notify parent that recording is complete
      widget.onRecordingComplete?.call();
    } catch (e) {
      debugPrint('Error canceling recording: $e');
    }
  }

  Future<void> _sendAudioMessage(String audioPath) async {
    // Save duration before it gets reset
    final int savedDuration = _recordingDuration.value;

    // Create a temporary message ID for optimistic update
    final currentUser = FirebaseAuth.instance.currentUser!;
    final tempMessageId = 'temp_${DateTime.now().millisecondsSinceEpoch}';

    // Create pending message for optimistic update
    // Use empty audioUrl to indicate it's still uploading
    final pendingMessage = MessageModel(
      messageId: tempMessageId,
      senderId: currentUser.uid,
      senderName: currentUser.displayName ?? 'user',
      message: '🎤 Voice message',
      timestamp: DateTime.now(),
      type: 'audio',
      audioUrl: '', // Empty URL indicates pending/uploading
      audioDuration: savedDuration,
    );

    // Add to pending messages without rebuilding entire screen
    widget.pendingMessages.value = [
      pendingMessage,
      ...widget.pendingMessages.value,
    ];

    // Scroll to bottom immediately to show pending message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.scrollController.hasClients) {
        widget.scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // Set uploading flag without setState to avoid rebuilding entire screen
    _isUploadingAudio.value = true;

    try {
      final File audioFile = File(audioPath);

      final chatService = ref.read(chatServiceProvider);
      final result = await chatService.sendAudioWithUpload(
        chatId: widget.chatId,
        audioFile: audioFile,
        audioDuration: savedDuration,
      );

      if (result == 'success') {
        // Clear all pending messages after successful upload
        // Firestore stream will show the real message
        widget.pendingMessages.value = [];
        // Notify parent that recording is complete
        widget.onRecordingComplete?.call();
      } else {
        // Remove pending message on failure
        widget.pendingMessages.value = widget.pendingMessages.value
            .where((msg) => msg.messageId != tempMessageId)
            .toList();
        if (mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: "Failed to send audio: $result",
          );
        }
      }
    } catch (e) {
      // Remove pending message on error
      widget.pendingMessages.value = widget.pendingMessages.value
          .where((msg) => msg.messageId != tempMessageId)
          .toList();
      if (mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Failed to send audio: $e",
        );
      }
    } finally {
      _isUploadingAudio.value = false;
      _recordingDuration.value = 0;

      // Delete the temporary file
      try {
        await File(audioPath).delete();
      } catch (e) {
        debugPrint('Error deleting temp audio file: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isRecording,
      builder: (context, isRecording, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: _isUploadingAudio,
          builder: (context, isUploadingAudio, child) {
            if (isRecording) {
              // Recording mode UI (Messenger style)
              return Row(
                children: [
                  // Cancel button
                  IconButton(
                    onPressed: _cancelRecording,
                    icon: const Icon(Icons.close, color: Colors.red, size: 28),
                  ),
                  // Recording indicator with duration
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          // Animated recording dot
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Duration
                          ValueListenableBuilder<int>(
                            valueListenable: _recordingDuration,
                            builder: (context, duration, child) {
                              return Text(
                                _formatRecordingDuration(duration),
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Stop button
                  IconButton(
                    onPressed: _stopRecording,
                    icon: const Icon(Icons.stop, color: Colors.red, size: 28),
                  ),
                  // Send button
                  FloatingActionButton(
                    onPressed: isUploadingAudio ? null : _sendRecording,
                    mini: true,
                    elevation: 0,
                    backgroundColor: Colors.blue,
                    shape: const CircleBorder(),
                    child: isUploadingAudio
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Ionicons.send,
                            color: Colors.white,
                            size: 20,
                          ),
                  ),
                ],
              );
            } else {
              // Return null when not recording - parent will show normal input bar
              return const SizedBox.shrink();
            }
          },
        );
      },
    );
  }

  // Expose methods to parent
  bool get isRecording => _isRecording.value;
  bool get isUploadingAudio => _isUploadingAudio.value;
  Future<void> startRecording() => _startRecording();
}
