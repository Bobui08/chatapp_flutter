import 'package:chatapp_flutter/features/chat/ui/request_screen.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

/// Chat List AppBar with title and notification badge
class ChatListAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int requestCount;
  final VoidCallback? onEditTap;

  const ChatListAppBar({super.key, required this.requestCount, this.onEditTap});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      centerTitle: false,
      automaticallyImplyLeading: false,
      title: Text(
        'YONTALK',
        style: GoogleFonts.manrope(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: Colors.black87,
        ),
      ),
      actions: [
        // Edit button
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            onPressed:
                onEditTap ??
                () {
                  // TODO: xử lý khi bấm edit
                },
            padding: const EdgeInsets.only(left: 20, bottom: 2),
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            icon: const Icon(Ionicons.create_outline, size: 25),
            tooltip: 'Edit',
          ),
        ),
        if (requestCount > 0)
          IconButton(
            onPressed: () => NavigationHelper.push(context, RequestScreen()),
            tooltip: "Pending Requests",
            icon: Stack(
              children: [
                const Icon(Ionicons.notifications_outline, size: 25),
                Positioned(
                  right: 0,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      requestCount.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Search bar for filtering chats
class ChatSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String searchQuery;

  const ChatSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Search here...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Colors.grey[400], size: 22),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[400], size: 20),
                  onPressed: onClear,
                )
              : Icon(Icons.mic, color: Colors.grey[400], size: 22),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 16,
          ),
        ),
      ),
    );
  }
}
