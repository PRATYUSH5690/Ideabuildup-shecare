import 'package:flutter/material.dart';

import 'edit_profile.dart';
import 'user_profile.dart';
import 'user_profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<UserProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = UserProfileService.load();
  }

  void _reloadProfile() {
    setState(() {
      _profileFuture = UserProfileService.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light Grey Background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Settings",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context), // Close the screen
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. PROFILE HEADER
            FutureBuilder<UserProfile?>(
              future: _profileFuture,
              builder: (context, snapshot) {
                return _buildProfileHeader(snapshot.data);
              },
            ),

            const SizedBox(height: 25),

            // 2. PREMIUM BANNER (Improvised Gradient)
            _buildPremiumBanner(),

            const SizedBox(height: 25),

            // 3. GOAL SECTION
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "My goal:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 10),
            _buildGoalChips(),

            const SizedBox(height: 25),

            // 4. SETTINGS LIST (Content from your screenshot)
            _buildSettingsItem(Icons.card_giftcard, "Refer a friend"),
            _buildSettingsItem(Icons.lock_outline, "Secret Chats profile"),
            _buildSettingsItem(Icons.settings_outlined, "App settings"),
            _buildSettingsItem(Icons.visibility_off_outlined, "Hide content"),
            _buildSettingsItem(Icons.phonelink_lock, "App lock"),
            _buildSettingsItem(Icons.insights, "Graphs & reports"),
            _buildSettingsItem(Icons.donut_large, "Cycle and ovulation"),
            _buildSettingsItem(Icons.notifications_none, "Reminders"),
            _buildSettingsItem(Icons.privacy_tip_outlined, "Privacy settings"),
            _buildSettingsItem(Icons.help_outline, "Help"),

            const SizedBox(height: 30),

            // 5. FOOTER (Trust Signal)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security, size: 40, color: Color(0xFF6A5AE0)), // SheCare Purple
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Your data is protected",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Your privacy is our top priority. We'll never sell your data.",
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 10),
            Text(
              "SheCare Version 1.0.0",
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildProfileHeader(UserProfile? profile) {
    final displayName = profile?.displayName?.trim();
    final email = profile?.email?.trim();

    final primaryLine =
        (displayName != null && displayName.isNotEmpty) ? displayName : (email ?? 'user@shecare.com');
    final secondaryLine =
        (displayName != null && displayName.isNotEmpty) ? (email ?? 'user@shecare.com') : null;

    return Column(
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(4), // Border width
              decoration: const BoxDecoration(
                color: Colors.white, // White border
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
                ],
              ),
              child: const CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFE0E0E0),
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6A5AE0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Text(
                  "Premium",
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
        const SizedBox(height: 12),
        Text(
          primaryLine,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        if (secondaryLine != null) ...[
          const SizedBox(height: 4),
          Text(
            secondaryLine,
            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
          ),
        ],
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            final updated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (context) => const EditProfileScreen()),
            );
            if (updated == true) {
              _reloadProfile();
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Text(
              "View profile",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A5AE0), Color(0xFF9C27B0)], // Purple to Magenta
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A5AE0).withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "View your Premium plan",
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "See how you're benefiting from SheCare Premium features.",
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "See your benefits",
              style: TextStyle(
                color: Color(0xFF6A5AE0),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildGoalChips() {
    // Horizontal list of goals
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip("Track cycle", true),
          _buildChip("Track pregnancy", false),
          _buildChip("Track perimenopause", false),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.black87 : Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildSettingsItem(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.black87),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: () {
          // Placeholder for future logic
        },
      ),
    );
  }
}