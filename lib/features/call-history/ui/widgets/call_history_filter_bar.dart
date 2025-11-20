import 'package:chatapp_flutter/features/call-history/providers/call_history_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CallHistoryFilterBar extends ConsumerWidget {
  const CallHistoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(callHistoryFilterProvider);

    return Container(
      height: 50,
      padding: EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFilterChip(
            context,
            ref,
            'All',
            CallFilter.all,
            currentFilter,
            Icons.call,
          ),
          SizedBox(width: 8),
          _buildFilterChip(
            context,
            ref,
            'Missed',
            CallFilter.missed,
            currentFilter,
            Icons.call_missed,
          ),
          SizedBox(width: 8),
          _buildFilterChip(
            context,
            ref,
            'Outgoing',
            CallFilter.outgoing,
            currentFilter,
            Icons.call_made,
          ),
          SizedBox(width: 8),
          _buildFilterChip(
            context,
            ref,
            'Incoming',
            CallFilter.incoming,
            currentFilter,
            Icons.call_received,
          ),
          SizedBox(width: 8),
          _buildFilterChip(
            context,
            ref,
            'Video',
            CallFilter.video,
            currentFilter,
            Icons.videocam,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    WidgetRef ref,
    String label,
    CallFilter filter,
    CallFilter currentFilter,
    IconData icon,
  ) {
    final isSelected = currentFilter == filter;

    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      child: FilterChip(
        selected: isSelected,
        showCheckmark: false,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            SizedBox(width: 4),
            Text(label),
          ],
        ),
        onSelected: (_) {
          ref.read(callHistoryFilterProvider.notifier).state = filter;
        },
        selectedColor: Color(0xFF667eea),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          fontSize: 13,
        ),
        backgroundColor: Colors.grey[200],
        elevation: isSelected ? 2 : 0,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

