import 'package:chatapp_flutter/features/chat/ui/request_screen.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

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
        style: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: Colors.black87,
        ),
      ),
      actions: [
        // Edit button
        IconButton(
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
