import 'package:chatapp_flutter/features/call-history/model/call_history_model.dart';
import 'package:flutter/material.dart';

class CallHistoryItem extends StatelessWidget {
  final CallHistoryModel call;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool selectionMode;

  const CallHistoryItem({
    super.key,
    required this.call,
    required this.onTap,
    required this.onLongPress,
    this.isSelected = false,
    this.selectionMode = false,
  });

  Color _getStatusColor() {
    if (call.isMissed) return Colors.red;
    if (call.isOutgoing) return Colors.green;
    return Colors.blue;
  }

  IconData _getCallIcon() {
    return call.isVideoCall ? Icons.videocam : Icons.phone;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      // Today
      final hour = timestamp.hour.toString().padLeft(2, '0');
      final minute = timestamp.minute.toString().padLeft(2, '0');
      return 'Today, $hour:$minute';
    } else if (difference.inDays == 1) {
      // Yesterday
      final hour = timestamp.hour.toString().padLeft(2, '0');
      final minute = timestamp.minute.toString().padLeft(2, '0');
      return 'Yesterday, $hour:$minute';
    } else if (difference.inDays < 7) {
      // This week
      final weekday = [
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ][timestamp.weekday - 1];
      final hour = timestamp.hour.toString().padLeft(2, '0');
      final minute = timestamp.minute.toString().padLeft(2, '0');
      return '$weekday, $hour:$minute';
    } else {
      // Older
      final day = timestamp.day.toString().padLeft(2, '0');
      final month = timestamp.month.toString().padLeft(2, '0');
      return '$day/$month/${timestamp.year}';
    }
  }

  String _getCallStatusText() {
    if (call.isMissed) {
      return call.isOutgoing ? 'Cancelled' : 'Missed';
    }
    return call.isOutgoing ? 'Outgoing' : 'Incoming';
  }

  Widget _buildAvatar() {
    final hasPhoto =
        call.otherUserPhotoUrl != null && call.otherUserPhotoUrl!.isNotEmpty;

    return CircleAvatar(
      radius: 28,
      backgroundColor: _getStatusColor().withOpacity(0.1),
      backgroundImage: hasPhoto ? NetworkImage(call.otherUserPhotoUrl!) : null,
      child: !hasPhoto
          ? Text(
              call.otherUserName?.substring(0, 1).toUpperCase() ?? 'U',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _getStatusColor(),
              ),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? _getStatusColor().withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                // Selection checkbox (if in selection mode)
                if (selectionMode)
                  Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Checkbox(
                      value: isSelected,
                      onChanged: (_) => onTap(),
                      activeColor: _getStatusColor(),
                    ),
                  ),

                // Avatar
                _buildAvatar(),

                SizedBox(width: 12),

                // Call info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name
                      Text(
                        call.otherUserName ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),

                      // Status and time
                      Row(
                        children: [
                          Icon(
                            call.isOutgoing
                                ? Icons.call_made
                                : Icons.call_received,
                            size: 14,
                            color: _getStatusColor(),
                          ),
                          SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _getCallStatusText(),
                              style: TextStyle(
                                fontSize: 13,
                                color: _getStatusColor(),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text('•', style: TextStyle(color: Colors.grey)),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              call.timestamp != null
                                  ? _formatTimestamp(call.timestamp!)
                                  : 'Unknown',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Duration (if not missed)
                      if (!call.isMissed && call.callDuration > 0)
                        Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'Duration: ${call.formattedDuration}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Call type icon
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCallIcon(),
                    size: 24,
                    color: _getStatusColor(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
