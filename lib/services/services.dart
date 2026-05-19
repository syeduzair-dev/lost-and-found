import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';

// ============================================================
// CLAIMS SERVICE
// ============================================================
class ClaimsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance; // ✅ ADD THIS

  Stream<List<ClaimModel>> getItemClaims(String itemId) {
    return _db
        .collection('claims')
        .where('itemId', isEqualTo: itemId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ClaimModel.fromFirestore(d)).toList());
  }

 Stream<List<ClaimModel>> getUserClaims(String userId) {
  return _db
      .collection('claims')
      .where('claimedById', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs
            .map((doc) => ClaimModel.fromFirestore(doc))
            .toList();
      });
}

  Future<String> submitClaim({
    required String itemId,
    required String itemTitle,
    required String claimedById,
    required String claimedByName,
    required String message,
    File? proofFile,
  }) async {
    String? proofUrl;

    if (proofFile != null) {
      final ref = _storage.ref().child('proofs/${claimedById}_$itemId.jpg');

      final uploadTask = await ref.putFile(
        proofFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      proofUrl = await uploadTask.ref.getDownloadURL();
    }

    final docRef = _db.collection('claims').doc();

    final claim = ClaimModel(
      id: docRef.id,
      itemId: itemId,
      itemTitle: itemTitle,
      claimedById: claimedById,
      claimedByName: claimedByName,
      message: message,
      proofUrl: proofUrl,
      createdAt: DateTime.now(),
    );

    await docRef.set(claim.toMap());

    await _db.collection('items').doc(itemId).update({
      'claimsCount': FieldValue.increment(1),
    });

    await _db.collection('users').doc(claimedById).update({
      'claimsCount': FieldValue.increment(1),
    });

    return docRef.id;
  }

  Future<void> updateClaimStatus(String claimId, ClaimStatus status) async {
    await _db.collection('claims').doc(claimId).update({
      'status': status.name,
    });
  }
}

// ============================================================
// CHAT SERVICE
// ============================================================
class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get or create a chat between two users
  Future<String> getOrCreateChat({
    required String userId1,
    required String user1Name,
    required String userId2,
    required String user2Name,
    String? itemId,
    String? itemTitle,
  }) async {
    // Look for existing chat
    final existing = await _db
        .collection('chats')
        .where('participantIds', arrayContains: userId1)
        .get();

    for (final doc in existing.docs) {
      final ids = List<String>.from(doc['participantIds']);
      if (ids.contains(userId2)) return doc.id;
    }

    // Create new chat
    final docRef = _db.collection('chats').doc();
    final chat = ChatModel(
      id: docRef.id,
      participantIds: [userId1, userId2],
      participantNames: {userId1: user1Name, userId2: user2Name},
      lastMessage: '',
      lastMessageAt: DateTime.now(),
      itemId: itemId,
      itemTitle: itemTitle,
    );
    await docRef.set(chat.toMap());
    return docRef.id;
  }

  Stream<List<ChatModel>> getUserChats(String userId) {
    return _db
        .collection('chats')
        .where('participantIds', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ChatModel.fromFirestore(d)).toList());
  }

  Stream<List<MessageModel>> getMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => MessageModel.fromFirestore(d)).toList());
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String content,
  }) async {
    final batch = _db.batch();

    final msgRef =
        _db.collection('chats').doc(chatId).collection('messages').doc();

    final message = MessageModel(
      id: msgRef.id,
      senderId: senderId,
      senderName: senderName,
      content: content,
      sentAt: DateTime.now(),
    );

    batch.set(msgRef, message.toMap());
    batch.update(_db.collection('chats').doc(chatId), {
      'lastMessage': content,
      'lastMessageAt': Timestamp.fromDate(DateTime.now()),
      'unreadCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  Future<void> markMessagesRead(String chatId) async {
    await _db.collection('chats').doc(chatId).update({'unreadCount': 0});
  }
}

// ============================================================
// NOTIFICATIONS SERVICE
// ============================================================
class NotificationService {
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.instance.getToken().then((token) {
      debugPrint("🔥 FCM TOKEN: $token");
    });

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    await _local.initialize(
      const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
    );

    // 🔥 FOREGROUND MESSAGE HANDLER
    FirebaseMessaging.onMessage.listen((message) {
      _showNotification(message);
    });

    // 🔥 WHEN APP OPEN FROM NOTIFICATION
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("Notification clicked: ${message.data}");
    });
  }

  static Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'channel_id',
      'Lost Found',
      channelDescription: 'App Notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _local.show(
      message.hashCode,
      message.notification?.title ?? 'New Notification',
      message.notification?.body ?? '',
      details,
    );
  }
}

// ============================================================
// FIRESTORE NOTIFICATIONS SERVICE
// ============================================================
class FirestoreNotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<NotificationModel>> getUserNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => NotificationModel.fromFirestore(d)).toList());
  }

  Future<void> createNotification(NotificationModel notification) async {
    await _db.collection('notifications').add(notification.toMap());
  }

  Future<void> markAsRead(String notificationId) async {
    await _db
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<void> markAllAsRead(String userId) async {
    final batch = _db.batch();
    final unread = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Stream<int> getUnreadCount(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.length);
  }
}
