import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_found_campus/screens/items/edit_item_loader_screen.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/main_shell.dart';
import '../screens/home/home_screen.dart';
import '../screens/items/item_detail_screen.dart';
import '../screens/items/post_item_screen.dart';
import '../screens/items/items_screen.dart';
import '../screens/claims/claim_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/auth/auth_screens_combined.dart';
import '../screens/auth/verify_screen.dart';
import '../screens/items/map_picker_screen.dart';

class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(AppAuthProvider auth) {
    auth.addListener(() => notifyListeners());
  }
}

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(AppAuthProvider auth) => GoRouter(
        refreshListenable: AuthRefreshNotifier(auth),
        navigatorKey: _rootNavigatorKey,
        initialLocation: '/splash',
        redirect: (context, state) {
          final user = FirebaseAuth.instance.currentUser;
          final isAuthRoute = state.matchedLocation.startsWith('/auth');
          final isVerifyRoute = state.matchedLocation == '/verify';
          final isSplash = state.matchedLocation == '/splash';

          if (isSplash) return null;

          // 1. User is not logged in
          if (user == null) {
            return isAuthRoute ? null : '/auth/login';
          }

          // 2. User is logged in but hasn't verified email yet
          if (!user.emailVerified) {
            return isVerifyRoute ? null : '/verify';
          }

          // 3. User is authenticated and verified, prevent returning to auth forms
          if (isAuthRoute || isVerifyRoute) {
            return '/home';
          }

          return null; // Keep original destination
        },
        routes: [
          GoRoute(
            path: '/splash',
            builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: '/map-picker',
            builder: (context, state) => const MapPickerScreen(),
          ),
          GoRoute(
            path: '/auth/login',
            builder: (context, state) => const LoginScreen(),
          ),
          GoRoute(
            path: '/auth/signup',
            builder: (context, state) => const SignupScreen(),
          ),
          GoRoute(
            path: '/verify',
            builder: (context, state) => const VerifyScreen(),
          ),
          GoRoute(
            path: '/auth/forgot-password',
            builder: (context, state) => const ForgotPasswordScreen(),
          ),
          ShellRoute(
            navigatorKey: _shellNavigatorKey,
            builder: (context, state, child) => MainShell(child: child),
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
              GoRoute(
                path: '/items',
                builder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  final status = extra?['status'] as ItemStatus?;
                  return ItemsScreen(initialStatus: status);
                },
              ),
              GoRoute(
                path: '/edit-item/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return EditItemLoaderScreen(itemId: id);
                },
              ),
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
              GoRoute(
                path: '/post-item',
                builder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  return PostItemScreen(editItem: extra?['item']);
                },
              ),
              GoRoute(
                path: '/item/:id',
                builder: (context, state) {
                  final itemId = state.pathParameters['id']!;
                  return ItemDetailScreen(itemId: itemId);
                },
              ),
              GoRoute(
                path: '/claim/:itemId',
                builder: (context, state) {
                  final itemId = state.pathParameters['itemId']!;
                  return ClaimScreen(itemId: itemId);
                },
              ),
              GoRoute(
                path: '/chat',
                builder: (context, state) => const ChatListScreen(),
              ),
              GoRoute(
                path: '/chat/:chatId',
                builder: (context, state) {
                  final chatId = state.pathParameters['chatId']!;
                  final extra = state.extra as Map<String, dynamic>?;
                  return ChatScreen(
                    chatId: chatId,
                    otherUserName: extra?['name'] ?? '',
                    otherUserId: extra?['userId'] ?? '',
                  );
                },
              ),
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationsScreen(),
              ),
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
              GoRoute(
                path: '/profile/edit',
                builder: (context, state) => const EditProfileScreen(),
              ),
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      );
}
