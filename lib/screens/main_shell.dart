import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../main.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _initialized = false;

  final List<String> _routes = [
    '/home',
    '/search',
    '/post-item',
    '/chat',
    '/profile'
  ];

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();

  //   // Sync bottom nav indicator with current route
  //   final location = GoRouterState.of(context).matchedLocation;
  //   final idx = _routes.indexWhere((r) => location.startsWith(r));
  //   if (idx != -1 && idx != _currentIndex) setState(() => _currentIndex = idx);

  //   // Start Firebase listeners exactly once per session
  //   if (!_initialized) {
  //     _initialized = true;
  //     final auth = context.read<AppAuthProvider>();
  //     if (auth.userId != null) _startListeners(auth.userId!);

  //     // Re-start if user logs in later
  //     auth.addListener(() {
  //       final uid = auth.userId;
  //       if (uid != null && !_initialized) { _initialized = true; _startListeners(uid); }
  //     });
  //   }
  // }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final location = GoRouterState.of(context).matchedLocation;
    final idx = _routes.indexWhere((r) => location.startsWith(r));

    if (idx != -1 && idx != _currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _currentIndex = idx);
      });
    }

    if (!_initialized) {
      _initialized = true;

      final auth = context.read<AppAuthProvider>();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final uid = auth.userId;
        if (uid != null) _startListeners(uid);

        auth.addListener(() {
          final newUid = auth.userId;
          if (newUid != null) _startListeners(newUid);
        });
      });
    }
  }

  void _startListeners(String uid) {
    if (!mounted) return;
    context.read<NotificationsProvider>().startListening(uid);
    context.read<ChatProvider>().listenToChats(uid);
    context.read<ItemsProvider>().startListening();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final notifications = context.watch<NotificationsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Scaffold(
      // Drawer is defined here so Scaffold.of(context).openDrawer() works from child screens
      drawer: _buildDrawer(context, auth, isDark),
      body: widget.child,
      bottomNavigationBar: Container(
        decoration:
            BoxDecoration(border: Border(top: BorderSide(color: dividerColor))),
        child: BottomNavigationBar(
          currentIndex: _currentIndex.clamp(0, 4),
          onTap: (idx) {
            setState(() => _currentIndex = idx);
            context.go(_routes[idx]);
          },
          items: [
            const BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), label: 'Home'),
            const BottomNavigationBarItem(
                icon: Icon(Icons.search_rounded), label: 'Search'),
            BottomNavigationBarItem(
              label: 'Post',
              icon: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
            ),
            BottomNavigationBarItem(
              label: 'Chat',
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.chat_bubble_rounded),
                  if (notifications.unreadCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 1.5)),
                      ),
                    ),
                ],
              ),
            ),
            const BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AppAuthProvider auth, bool isDark) {
    final user = auth.userProfile;
    return Drawer(
      width: 280,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            color: AppTheme.primaryBlue,
            width: double.infinity,
            padding:
                const EdgeInsets.only(top: 52, left: 20, right: 20, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(18)),
                  child: Center(
                    child: Text(
                      user?.name.isNotEmpty == true
                          ? user!.name[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(user?.name ?? 'Student',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
                Text(user?.email ?? '',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8), fontSize: 13)),
                if (user?.department != null)
                  Text(user!.department!,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.6), fontSize: 12)),
              ],
            ),
          ),
          // Nav items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _DrawerItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    onTap: () => _nav(context, '/home')),
                _DrawerItem(
                    icon: Icons.inventory_2_rounded,
                    label: 'My Posts',
                    onTap: () => _nav(context, '/profile')),
                _DrawerItem(
                    icon: Icons.assignment_rounded,
                    label: 'My Claims',
                    onTap: () => _nav(context, '/profile')),
                _DrawerItem(
                    icon: Icons.notifications_rounded,
                    label: 'Notifications',
                    onTap: () => _nav(context, '/notifications')),
                _DrawerItem(
                    icon: Icons.chat_bubble_rounded,
                    label: 'Messages',
                    onTap: () => _nav(context, '/chat')),
                _DrawerItem(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () => _nav(context, '/settings')),
                _DrawerItem(
                    icon: Icons.help_outline_rounded,
                    label: 'Help & Support',
                    onTap: () {}),
                const Divider(height: 1),
                _DrawerItem(
                  icon: Icons.logout_rounded,
                  label: 'Logout',
                  color: Colors.red,
                  onTap: () async {
                    Navigator.pop(context);
                    await auth.signOut();
                    if (context.mounted) context.go('/auth/login');
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Lost & Found Campus v1.0',
                style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          ),
        ],
      ),
    );
  }

  void _nav(BuildContext context, String route) {
    Navigator.pop(context);
    context.go(route);
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _DrawerItem(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).textTheme.bodyLarge?.color;
    return ListTile(
      leading: Icon(icon, color: c, size: 20),
      title: Text(label,
          style:
              TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c)),
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    );
  }
}
