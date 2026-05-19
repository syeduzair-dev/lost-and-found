import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/providers.dart';
import '../../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/profile'),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const _SectionLabel('Appearance'),
          _SettingsTile(
            icon: Icons.dark_mode_rounded,
            iconBg: const Color(0xFF1E293B),
            iconColor: const Color(0xFFF1F5F9),
            title: 'Dark Mode',
            subtitle: 'Switch to dark theme',
            trailing: Switch.adaptive(
              value: theme.isDark,
              activeColor: AppTheme.primaryBlue,
              onChanged: (_) => theme.toggleTheme(),
            ),
          ),
          const _SectionLabel('Notifications'),
          const _SettingsTile(
            icon: Icons.notifications_rounded,
            iconBg: const Color(0xFFEFF6FF),
            iconColor: AppTheme.primaryBlue,
            title: 'Push Notifications',
            subtitle: 'Receive alerts on device',
            trailing: _PrefSwitch(prefKey: 'push_notif', defaultValue: true),
          ),
          const _SettingsTile(
            icon: Icons.email_rounded,
            iconBg: const Color(0xFFF0FDF4),
            iconColor: const Color(0xFF16A34A),
            title: 'Email Notifications',
            subtitle: 'Receive alerts via email',
            trailing: _PrefSwitch(prefKey: 'email_notif', defaultValue: false),
          ),
          const _SettingsTile(
            icon: Icons.assignment_turned_in_rounded,
            iconBg: const Color(0xFFFFF7ED),
            iconColor: const Color(0xFFF59E0B),
            title: 'Claim Alerts',
            subtitle: 'When someone claims your item',
            trailing: _PrefSwitch(prefKey: 'claim_notif', defaultValue: true),
          ),
          const _SettingsTile(
            icon: Icons.search_rounded,
            iconBg: const Color(0xFFFDF4FF),
            iconColor: const Color(0xFF9333EA),
            title: 'Item Match Alerts',
            subtitle: 'When a match is found for your post',
            trailing: _PrefSwitch(prefKey: 'match_notif', defaultValue: true),
          ),
          const _SectionLabel('Account'),
          _SettingsTile(
            icon: Icons.person_rounded,
            iconBg: const Color(0xFFEFF6FF),
            iconColor: AppTheme.primaryBlue,
            title: 'Edit Profile',
            onTap: () => context.go('/profile/edit'),
          ),
          _SettingsTile(
            icon: Icons.lock_rounded,
            iconBg: const Color(0xFFF1F5F9),
            iconColor: const Color(0xFF475569),
            title: 'Change Password',
            onTap: () => _showChangePasswordDialog(context, auth),
          ),
          const _SectionLabel('Support'),
          _SettingsTile(
            icon: Icons.help_outline_rounded,
            iconBg: const Color(0xFFF0FDF4),
            iconColor: const Color(0xFF16A34A),
            title: 'Help & Support',
            onTap: () =>
                launchUrl(Uri.parse('mailto:support@lostfoundcampus.app')),
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            iconBg: const Color(0xFFF1F5F9),
            iconColor: const Color(0xFF475569),
            title: 'Privacy Policy',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.description_outlined,
            iconBg: const Color(0xFFF1F5F9),
            iconColor: const Color(0xFF475569),
            title: 'Terms of Service',
            onTap: () {},
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFEF2F2),
                foregroundColor: Colors.red,
                side: const BorderSide(color: Color(0xFFFECACA)),
                elevation: 0,
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
              onPressed: () => _confirmLogout(context, auth),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              'Lost & Found Campus v1.0.0',
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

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
                context.go('/auth/login'); // ONLY THIS (no loop pop)
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  // void _showChangePasswordDialog(BuildContext context, AppAuthProvider auth) {
  //   showDialog(
  //     context: context,
  //     builder: (_) => AlertDialog(
  //       title: const Text('Reset Password'),
  //       content: Text(
  //         'We\'ll send a reset link to:\n${auth.userProfile?.email ?? ''}',
  //         style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
  //       ),
  //       actions: [
  //         TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text('Cancel')),
  //         ElevatedButton(
  //           onPressed: () async {
  //             final email = auth.userProfile?.email ?? '';
  //             Navigator.pop(context);
  //             await auth.sendPasswordResetEmail(email);
  //             if (context.mounted) {
  //               ScaffoldMessenger.of(context).showSnackBar(
  //                 const SnackBar(
  //                     content: Text('Reset email sent! Check your inbox.')),
  //               );
  //             }
  //           },
  //           child: const Text('Send Email'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Something went wrong';
    }
  }

  void _showChangePasswordDialog(
    BuildContext context,
    AppAuthProvider auth,
  ) {
    final email = auth.userProfile?.email;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Row(
          children: [
            Icon(Icons.lock_reset_rounded, color: Color(0xFF0D6B4D)),
            SizedBox(width: 10),
            Text('Reset Password'),
          ],
        ),
        content: Text(
          email == null || email.isEmpty
              ? "No email found for this account."
              : "We will send a reset link to:\n\n$email",
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D6B4D),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send_rounded),
            label: const Text('Send Email'),
            onPressed: email == null || email.isEmpty
                ? null
                : () async {
                    Navigator.pop(dialogContext);

                    try {
                      await FirebaseAuth.instance
                          .sendPasswordResetEmail(email: email);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Reset email sent successfully!'),
                            backgroundColor: Color(0xFF16A34A),
                          ),
                        );
                      }
                    } on FirebaseAuthException catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.message ?? 'Something went wrong'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }

  // void _showDeleteDialog(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (_) => AlertDialog(
  //       title: const Text('Delete Account'),
  //       content: const Text(
  //           'This action is irreversible. All data will be permanently deleted.'),
  //       actions: [
  //         TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text('Cancel')),
  //         ElevatedButton(
  //           style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Delete'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  void _showDeleteDialog(BuildContext context, AppAuthProvider auth) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete Account'),
      content: const Text(
        'This action is irreversible. All data will be permanently deleted.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),

          onPressed: () async {
            try {
              final user = FirebaseAuth.instance.currentUser;

              Navigator.pop(dialogContext); // close dialog first

              if (user != null) {
                await user.delete(); // 🔥 delete firebase account
              }

              await auth.signOut(); // clear provider/session

              if (context.mounted) {
                context.go('/auth/login'); // safe navigation
              }
            } on FirebaseAuthException catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.message ?? 'Failed to delete account'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },

          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF94A3B8),
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final Color? titleColor;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconBg,
    this.iconColor = const Color(0xFF475569),
    required this.title,
    this.titleColor,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFE2E8F0))),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: iconBg, borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: titleColor)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
            trailing ??
                (onTap != null
                    ? const Icon(Icons.chevron_right_rounded,
                        color: Color(0xFF94A3B8))
                    : const SizedBox()),
          ],
        ),
      ),
    );
  }
}

class _PrefSwitch extends StatefulWidget {
  final String prefKey;
  final bool defaultValue;
  const _PrefSwitch({required this.prefKey, required this.defaultValue});

  @override
  State<_PrefSwitch> createState() => _PrefSwitchState();
}

class _PrefSwitchState extends State<_PrefSwitch> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.defaultValue;
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(
        () => _value = prefs.getBool(widget.prefKey) ?? widget.defaultValue);
  }

  Future<void> _toggle(bool v) async {
    setState(() => _value = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(widget.prefKey, v);
  }

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: _value,
      activeColor: AppTheme.primaryBlue,
      onChanged: _toggle,
    );
  }
}
