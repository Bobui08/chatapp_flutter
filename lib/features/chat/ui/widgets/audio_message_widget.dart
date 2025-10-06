import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class AudioMessageWidget extends StatefulWidget {
  final String audioUrl;
  final int audioDuration;
  final bool isMe;

  const AudioMessageWidget({
    super.key,
    required this.audioUrl,
    required this.audioDuration,
    required this.isMe,
  });

  @override
  State<AudioMessageWidget> createState() => _AudioMessageWidgetState();
}

class _AudioMessageWidgetState extends State<AudioMessageWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  late List<double> _waveformBars;

  @override
  void initState() {
    super.initState();
    _totalDuration = Duration(seconds: widget.audioDuration);
    _waveformBars = _generateWaveformBars();
    _setupPlayer();
  }

  Future<void> _setupPlayer() async {
    // Set audio mode for better compatibility
    await _audioPlayer.setReleaseMode(ReleaseMode.stop);
    await _audioPlayer.setPlayerMode(PlayerMode.mediaPlayer);

    // Setup audio player listeners
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() {
          _totalDuration = duration;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentPosition = Duration.zero;
        });
      }
    });
  }

  // Generate fake waveform bars like Messenger/WhatsApp
  // Always looks good regardless of audio content
  List<double> _generateWaveformBars() {
    // Use audioUrl hashCode if available, otherwise use audioDuration
    final seed = widget.audioUrl.isNotEmpty
        ? widget.audioUrl.hashCode
        : widget.audioDuration;
    final random = Random(seed); // Consistent for same URL/duration
    final barCount = 40;
    return List.generate(barCount, (index) {
      // Generate heights between 0.3 and 1.0 for visual appeal
      return 0.3 + random.nextDouble() * 0.7;
    });
  }

  Future<void> _togglePlayPause() async {
    // Don't allow playing if audioUrl is empty (pending message)
    if (widget.audioUrl.isEmpty) {
      debugPrint('Cannot play audio: message is still uploading');
      return;
    }

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        // Update UI immediately before playing
        setState(() {
          _isPlaying = true;
        });

        if (_currentPosition == Duration.zero) {
          // Play directly from URL instead of downloading
          debugPrint('Playing audio from URL: ${widget.audioUrl}');
          try {
            await _audioPlayer.play(UrlSource(widget.audioUrl));
          } catch (e) {
            // Revert state if play fails
            if (mounted) {
              setState(() {
                _isPlaying = false;
              });
            }
            rethrow;
          }
        } else {
          await _audioPlayer.resume();
        }
      }
    } catch (e) {
      debugPrint('Error toggling play/pause: $e');
      // Make sure state is correct on error
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalDuration.inMilliseconds > 0
        ? _currentPosition.inMilliseconds / _totalDuration.inMilliseconds
        : 0.0;

    // Check if this is a pending message (empty audioUrl)
    final isPending = widget.audioUrl.isEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      constraints: const BoxConstraints(maxWidth: 280),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play/Pause button
          GestureDetector(
            onTap: _togglePlayPause,
            child: Opacity(
              opacity: isPending ? 0.5 : 1.0,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.isMe ? Colors.white : Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: isPending
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              widget.isMe ? Colors.blue : Colors.white,
                            ),
                          ),
                        ),
                      )
                    : Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: widget.isMe ? Colors.blue : Colors.white,
                        size: 24,
                      ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Waveform and duration
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Custom Waveform Bars (Messenger-style)
                SizedBox(
                  height: 40,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: List.generate(_waveformBars.length, (index) {
                      final barProgress = index / _waveformBars.length;
                      final isPlayed = barProgress <= progress;

                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: isPlayed
                                ? (widget.isMe ? Colors.white : Colors.blue)
                                : (widget.isMe
                                      ? Colors.white.withValues(alpha: 0.3)
                                      : Colors.grey[300]),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          height: 40 * _waveformBars[index],
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 4),
                // Duration text
                Text(
                  _isPlaying || _currentPosition.inSeconds > 0
                      ? '${_formatDuration(_currentPosition)} / ${_formatDuration(_totalDuration)}'
                      : _formatDuration(_totalDuration),
                  style: TextStyle(
                    fontSize: 11,
                    color: widget.isMe ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
