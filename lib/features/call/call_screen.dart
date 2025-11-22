import 'package:flutter/material.dart';
import 'package:videosdk/videosdk.dart';
import '../../common/services/videosdk_service.dart';

class CallScreen extends StatefulWidget {
  final String meetingId;
  final String userName;
  final bool isVideoCall;

  const CallScreen({
    super.key,
    required this.meetingId,
    required this.userName,
    this.isVideoCall = true,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  late Room _room;
  Map<String, Participant> participants = {};
  bool isMicOn = true;
  bool isCameraOn = true;
  DateTime? _callStartTime;

  @override
  void initState() {
    super.initState();
    _callStartTime = DateTime.now();
    _initializeMeeting();
  }

  Future<void> _initializeMeeting() async {
    try {
      final token = await VideoSDKService.getToken();

      _room = VideoSDK.createRoom(
        roomId: widget.meetingId,
        token: token,
        displayName: widget.userName,
        micEnabled: true,
        camEnabled: widget.isVideoCall,
        defaultCameraIndex: 1, // Front camera
      );

      _room.on(Events.roomJoined, () {
        setState(() {
          participants[_room.localParticipant.id] = _room.localParticipant;
        });
      });

      _room.on(Events.participantJoined, (Participant participant) {
        setState(() {
          participants[participant.id] = participant;
        });
      });

      _room.on(Events.participantLeft, (String participantId) {
        setState(() {
          participants.remove(participantId);
        });
      });

      _room.join();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error joining call: $e')));
        Navigator.pop(context);
      }
    }
  }

  void _toggleMic() {
    if (isMicOn) {
      _room.muteMic();
    } else {
      _room.unmuteMic();
    }
    setState(() {
      isMicOn = !isMicOn;
    });
  }

  void _toggleCamera() {
    if (isCameraOn) {
      _room.disableCam();
    } else {
      _room.enableCam();
    }
    setState(() {
      isCameraOn = !isCameraOn;
    });
  }

  void _leaveCall() {
    _room.leave();

    // Calculate call duration in seconds
    int callDuration = 0;
    if (_callStartTime != null) {
      callDuration = DateTime.now().difference(_callStartTime!).inSeconds;
    }

    // Return duration to previous screen
    Navigator.pop(context, callDuration);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Meeting ID: ${widget.meetingId}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    '${participants.length} participant(s)',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Video Grid
            Expanded(
              child: participants.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: participants.length > 2 ? 2 : 1,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: participants.length,
                      itemBuilder: (context, index) {
                        final participant = participants.values.elementAt(
                          index,
                        );
                        return ParticipantTile(
                          participant: participant,
                          isVideoCall: widget.isVideoCall,
                        );
                      },
                    ),
            ),

            // Controls
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Mic button
                  FloatingActionButton(
                    heroTag: 'mic_button',
                    onPressed: _toggleMic,
                    backgroundColor: isMicOn ? Colors.white : Colors.red,
                    child: Icon(
                      isMicOn ? Icons.mic : Icons.mic_off,
                      color: isMicOn ? Colors.black : Colors.white,
                    ),
                  ),

                  // End call button
                  FloatingActionButton(
                    heroTag: 'end_call_button',
                    onPressed: _leaveCall,
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.call_end, color: Colors.white),
                  ),

                  // Camera button (only for video calls)
                  if (widget.isVideoCall)
                    FloatingActionButton(
                      heroTag: 'camera_button',
                      onPressed: _toggleCamera,
                      backgroundColor: isCameraOn ? Colors.white : Colors.red,
                      child: Icon(
                        isCameraOn ? Icons.videocam : Icons.videocam_off,
                        color: isCameraOn ? Colors.black : Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _room.leave();
    super.dispose();
  }
}

// Participant Tile Widget
class ParticipantTile extends StatefulWidget {
  final Participant participant;
  final bool isVideoCall;

  const ParticipantTile({
    super.key,
    required this.participant,
    required this.isVideoCall,
  });

  @override
  State<ParticipantTile> createState() => _ParticipantTileState();
}

class _ParticipantTileState extends State<ParticipantTile> {
  Stream? videoStream;
  Stream? audioStream;

  @override
  void initState() {
    super.initState();

    widget.participant.streams.forEach((key, stream) {
      if (stream.kind == 'video') {
        setState(() => videoStream = stream);
      } else if (stream.kind == 'audio') {
        setState(() => audioStream = stream);
      }
    });

    widget.participant.on(Events.streamEnabled, (Stream stream) {
      if (stream.kind == 'video') {
        setState(() => videoStream = stream);
      } else if (stream.kind == 'audio') {
        setState(() => audioStream = stream);
      }
    });

    widget.participant.on(Events.streamDisabled, (Stream stream) {
      if (stream.kind == 'video') {
        setState(() => videoStream = null);
      } else if (stream.kind == 'audio') {
        setState(() => audioStream = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Video or Avatar
          if (widget.isVideoCall && videoStream != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: RTCVideoView(
                videoStream?.renderer as RTCVideoRenderer,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              ),
            )
          else
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blue,
                child: Text(
                  widget.participant.displayName[0].toUpperCase(),
                  style: const TextStyle(fontSize: 32, color: Colors.white),
                ),
              ),
            ),

          // Name label
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.participant.displayName,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  if (audioStream == null) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.mic_off, color: Colors.red, size: 16),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
