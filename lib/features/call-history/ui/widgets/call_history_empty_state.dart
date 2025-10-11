import 'package:flutter/material.dart';

class CallHistoryEmptyState extends StatelessWidget {
  final String message;

  const CallHistoryEmptyState({super.key, this.message = 'No calls yet'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon
          Container(
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Color(0xFF667eea).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.phone_disabled_outlined,
              size: 80,
              color: Color(0xFF667eea),
            ),
          ),
          SizedBox(height: 24),

          // Message
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),

          // Description
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'You haven\'t made any calls yet.\nStart your first call now!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
