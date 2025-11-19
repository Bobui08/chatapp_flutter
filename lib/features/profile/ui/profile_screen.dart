import 'package:chatapp_flutter/features/chat/providers/user_profile_provider.dart';
import 'package:chatapp_flutter/features/profile/ui/widgets/profile_header.dart';
import 'package:chatapp_flutter/features/profile/ui/widgets/profile_info_card.dart';
import 'package:chatapp_flutter/features/profile/ui/widgets/profile_section_title.dart';
import 'package:chatapp_flutter/features/profile/ui/widgets/profile_settings_card.dart';
import 'package:chatapp_flutter/features/profile/ui/widgets/profile_settings_tile.dart';
import 'package:chatapp_flutter/features/profile/ui/widgets/profile_logout_button.dart';
import 'package:chatapp_flutter/features/qr/ui/my_qr_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? lastUserId;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final profileNotifier = ref.read(userProfileProvider.notifier);
    final currentUser = FirebaseAuth.instance.currentUser;

    // check if user has changed and refresh data if needed
    if (currentUser?.uid != lastUserId) {
      lastUserId = currentUser?.uid;
      // use addPostCallBack to avoid calling setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          profileNotifier.refreshUserData();
        }
      });
    }

    if (profile.isLoading!) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // Modern App Bar with Gradient
          SliverAppBar(
            expandedHeight: 280,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: ProfileHeader(
                photoURL: profile.photoURL,
                name: profile.name,
                email: profile.email,
                isUploading: profile.isUpLoading!,
                profileNotifier: profileNotifier,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MyQRScreen()),
                  );
                },
                tooltip: "My QR Code",
                icon: Icon(Icons.qr_code_scanner_outlined, color: Colors.white),
              ),
              IconButton(
                onPressed: () => profileNotifier.refreshUserData(),
                tooltip: "Refresh Profile",
                icon: Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),

          // Content
          SliverPadding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom + 120,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  // Info Card
                  ProfileInfoCard(
                    icon: Icons.calendar_today,
                    title: "Member Since",
                    subtitle: profile.createdAt != null
                        ? DateFormat('MMMM d, y').format(profile.createdAt!)
                        : 'Date not available',
                  ),
                  SizedBox(height: 12),

                  // Settings Section
                  ProfileSectionTitle(title: "Settings"),
                  SizedBox(height: 8),
                  ProfileSettingsCard(
                    children: [
                      ProfileSettingsTile(
                        icon: Icons.person_outline,
                        title: "Account",
                        subtitle: "Privacy, security, change email",
                        onTap: () {},
                      ),
                      Divider(height: 1),
                      ProfileSettingsTile(
                        icon: Icons.notifications_outlined,
                        title: "Notifications",
                        subtitle: "Message, group & call tones",
                        onTap: () {},
                      ),
                      Divider(height: 1),
                      ProfileSettingsTile(
                        icon: Icons.help_outline,
                        title: "Help",
                        subtitle: "Help center, contact us, privacy policy",
                        onTap: () {},
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Logout Button
                  ProfileLogoutButton(profileNotifier: profileNotifier),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
