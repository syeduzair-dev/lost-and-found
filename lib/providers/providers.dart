import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/services.dart';
import '../services/items_service.dart';

// ============================================================
// AUTH PROVIDER
// ============================================================

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _firebaseUser;
  UserModel? _userProfile;

  bool _isLoading = false;
  String? _error;

  StreamSubscription<User?>? _authSub;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userProfile => _userProfile;
  User? get user => _firebaseUser; // 👈 add this
  bool get isAuthenticated => _firebaseUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get userId => _firebaseUser?.uid;

  AppAuthProvider() {
    _authSub = _authService.authStateChanges.listen(_onAuthChanged);
  }

  // ======================================================
  // AUTH STATE
  // ======================================================
  Future<void> _onAuthChanged(User? user) async {
    _firebaseUser = user;

    if (user != null) {
      _userProfile = await _authService.getUserProfile(user.uid);
    } else {
      _userProfile = null;
    }

    notifyListeners();
  }

  // ======================================================
  // SIGN UP (FULL FIX)
  // ======================================================
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    String? studentId,
    String? department,
  }) async {
    _setLoading(true);
    try {
      await _authService.signUp(
        email: email,
        password: password,
        name: name,
        studentId: studentId,
        department: department,
      );

      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ======================================================
  // SIGN IN
  // ======================================================
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      await _authService.signIn(email: email, password: password);
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ======================================================
  // EMAIL VERIFICATION (FIXED)
  // ======================================================

  Future<bool> isEmailVerified() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    await user.reload();
    return user.emailVerified;
  }

  Future<void> sendEmailVerification() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<bool> checkEmailVerified() async {
    final verified = await isEmailVerified();

    if (verified && userId != null) {
      await updateProfile({"isVerified": true});
    }

    return verified;
  }

  // ======================================================
  // TEMP USER (FIXED LOGIC)
  // ======================================================
  Future<bool> createTempUser({
    required String name,
    required String email,
  }) async {
    _setLoading(true);
    try {
      await _authService.createTempUser(
        name: name,
        email: email,
        password: '',
      );

      // IMPORTANT: send email verification
      await sendEmailVerification();

      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ======================================================
  // COMPLETE PROFILE
  // ======================================================
  Future<bool> completeProfile({
    required String studentId,
    required String department,
    required String password,
  }) async {
    _setLoading(true);
    try {
      if (userId == null) return false;

      await _authService.updateUserProfile(userId!, {
        "studentId": studentId,
        "department": department,
        "passwordSet": true,
        "isCompleted": true,
      });

      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ======================================================
  // PASSWORD RESET
  // ======================================================
  Future<bool> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    try {
      await _authService.sendPasswordResetEmail(email);
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ======================================================
  // PROFILE
  // ======================================================
  Future<void> refreshProfile() async {
    if (userId == null) return;
    _userProfile = await _authService.getUserProfile(userId!);
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (userId == null) return;
    await _authService.updateUserProfile(userId!, data);
    await refreshProfile();
  }

  // ======================================================
  // SIGN OUT
  // ======================================================
  Future<void> signOut() async {
    await _authService.signOut();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  // ======================================================
  // ERROR HANDLING
  // ======================================================
  String _authError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'Email already registered.';
      case 'invalid-email':
        return 'Please enter a valid email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

// ============================================================
// ITEMS PROVIDER
// ============================================================
class ItemsProvider extends ChangeNotifier {
  final ItemsService _service = ItemsService();
  List<ItemModel> _items = [];
  bool _isLoading = false;
  String? _error;
  ItemStatus? _statusFilter;
  ItemCategory? _categoryFilter;
  String _searchQuery = '';
  StreamSubscription<List<ItemModel>>? _sub;

  List<ItemModel> get items => _filteredItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ItemStatus? get statusFilter => _statusFilter;
  ItemCategory? get categoryFilter => _categoryFilter;

  List<ItemModel> get _filteredItems {
    List<ItemModel> list = _items;

    // 🔵 STATUS FILTER
    if (_statusFilter != null) {
      list = list.where((i) => i.status == _statusFilter).toList();
    }

    // 🟢 CATEGORY FILTER
    if (_categoryFilter != null) {
      list = list.where((i) => i.category == _categoryFilter).toList();
    }

    // 🔍 SEARCH FILTER
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where((i) =>
              i.title.toLowerCase().contains(q) ||
              i.description.toLowerCase().contains(q) ||
              i.location.toLowerCase().contains(q))
          .toList();
    }

    return list;
  }

  void startListening() {
    _isLoading = true;
    notifyListeners();

    _sub?.cancel();

    _sub = _service.getItemsStream().listen((items) {
      _items = items;
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  void setStatusFilter(ItemStatus? s) {
    _statusFilter = s;
    startListening();
  }

  void setCategoryFilter(ItemCategory? c) {
    _categoryFilter = c;
    startListening();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _categoryFilter = null;
    _searchQuery = '';
    startListening();
  }

  Future<String?> postItem(ItemModel item, List<File> images) async {
    _setLoading(true);
    try {
      final id = await _service.postItem(item, images);
      _error = null;
      return id;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteItem(String id) => _service.deleteItem(id);
  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ============================================================
// CHAT PROVIDER
// ============================================================
class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();
  List<ChatModel> _chats = [];
  List<MessageModel> _currentMessages = [];
  StreamSubscription<List<ChatModel>>? _chatsSub;
  StreamSubscription<List<MessageModel>>? _msgSub;

  List<ChatModel> get chats => _chats;
  List<MessageModel> get currentMessages => _currentMessages;

  void listenToChats(String userId) {
    _chatsSub?.cancel();
    _chatsSub = _chatService.getUserChats(userId).listen((c) {
      _chats = c;
      notifyListeners();
    });
  }

  void listenToMessages(String chatId) {
    _msgSub?.cancel();
    _currentMessages = [];
    _msgSub = _chatService.getMessages(chatId).listen((m) {
      _currentMessages = m;
      notifyListeners();
    });
  }

  Future<String> getOrCreateChat(
          {required String userId1,
          required String user1Name,
          required String userId2,
          required String user2Name,
          String? itemId,
          String? itemTitle}) =>
      _chatService.getOrCreateChat(
          userId1: userId1,
          user1Name: user1Name,
          userId2: userId2,
          user2Name: user2Name,
          itemId: itemId,
          itemTitle: itemTitle);

  Future<void> sendMessage(
          {required String chatId,
          required String senderId,
          required String senderName,
          required String content}) =>
      _chatService.sendMessage(
          chatId: chatId,
          senderId: senderId,
          senderName: senderName,
          content: content);

  Future<void> markRead(String chatId) => _chatService.markMessagesRead(chatId);

  @override
  void dispose() {
    _chatsSub?.cancel();
    _msgSub?.cancel();
    super.dispose();
  }
}

// ============================================================
// NOTIFICATIONS PROVIDER
// ============================================================
class NotificationsProvider extends ChangeNotifier {
  final FirestoreNotificationService _service = FirestoreNotificationService();
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  StreamSubscription<List<NotificationModel>>? _notifSub;
  StreamSubscription<int>? _countSub;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  void startListening(String userId) {
    _notifSub?.cancel();
    _countSub?.cancel();
    _notifSub = _service.getUserNotifications(userId).listen((n) {
      _notifications = n;
      notifyListeners();
    });
    _countSub = _service.getUnreadCount(userId).listen((c) {
      _unreadCount = c;
      notifyListeners();
    });
  }

  Future<void> markAsRead(String id) => _service.markAsRead(id);
  Future<void> markAllAsRead(String uid) => _service.markAllAsRead(uid);

  @override
  void dispose() {
    _notifSub?.cancel();
    _countSub?.cancel();
    super.dispose();
  }
}

// ============================================================
// THEME PROVIDER
// ============================================================
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _themeMode =
        (p.getBool('isDarkMode') ?? false) ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    final p = await SharedPreferences.getInstance();
    await p.setBool('isDarkMode', isDark);
    notifyListeners();
  }
}
