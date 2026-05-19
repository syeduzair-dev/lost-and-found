import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/providers.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.userProfile;

    return Drawer(
      child: Column(
        children: [
          // ================= HEADER =================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF0D6B4D),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child:
                        (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                            ? Image.network(
                                user.photoUrl!,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  size: 35,
                                  color: Color(0xFF0D6B4D),
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                size: 35,
                                color: Color(0xFF0D6B4D),
                              ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Lost & Found Campus",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ================= MENU =================
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Home'),
                  onTap: () => context.go('/home'),
                ),
                ListTile(
                  leading: const Icon(Icons.search),
                  title: const Text('Search'),
                  onTap: () => context.go('/search'),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: const Text('Notifications'),
                  onTap: () => context.go('/notifications'),
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                  onTap: () => context.go('/settings'),
                ),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Profile'),
                  onTap: () => context.go('/profile'),
                ),
              ],
            ),
          ),

          const Divider(),

          // ================= LOGOUT (FIXED LIKE SETTINGS) =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () => _confirmLogout(context, auth),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // LOGOUT DIALOG (SAME STYLE AS SETTINGS SCREEN)
  // =========================================================
  void _confirmLogout(BuildContext context, AppAuthProvider auth) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(dialogContext); // close dialog first

              await auth.signOut();

              if (context.mounted) {
                context.go('/auth/login'); // clean navigation
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
