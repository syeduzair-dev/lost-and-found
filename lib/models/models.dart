// ============================================================
// USER MODEL
// ============================================================
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String? department;
  final String? studentId;
  final String? phone;
  final int postsCount;
  final int claimsCount;
  final int resolvedCount;
  final bool isAdmin;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.department,
    this.studentId,
    this.phone,
    this.postsCount = 0,
    this.claimsCount = 0,
    this.resolvedCount = 0,
    this.isAdmin = false,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      department: data['department'],
      studentId: data['studentId'],
      phone: data['phone'],
      postsCount: data['postsCount'] ?? 0,
      claimsCount: data['claimsCount'] ?? 0,
      resolvedCount: data['resolvedCount'] ?? 0,
      isAdmin: data['isAdmin'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'department': department,
        'studentId': studentId,
        'phone': phone,
        'postsCount': postsCount,
        'claimsCount': claimsCount,
        'resolvedCount': resolvedCount,
        'isAdmin': isAdmin,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  UserModel copyWith({
    String? name,
    String? photoUrl,
    String? department,
    String? studentId,
    String? phone,
    int? postsCount,
    int? claimsCount,
    int? resolvedCount,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      department: department ?? this.department,
      studentId: studentId ?? this.studentId,
      phone: phone ?? this.phone,
      postsCount: postsCount ?? this.postsCount,
      claimsCount: claimsCount ?? this.claimsCount,
      resolvedCount: resolvedCount ?? this.resolvedCount,
      isAdmin: isAdmin,
      createdAt: createdAt,
    );
  }
}

// ============================================================
// ITEM MODEL
// ============================================================
enum ItemStatus { lost, found, claimed, resolved }

enum ItemCategory { books, electronics, bags, idCards, keys, phones, other }

class ItemModel {
  final String id;
  final String title;
  final String description;
  final ItemStatus status;
  final ItemCategory category;
  final String location;
  final double? lat;
  final double? lng;
  final List<String> imageUrls;
  final String postedById;
  final String postedByName;
  final String? postedByPhoto;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int viewsCount;
  final int claimsCount;
  final bool isApproved;

  ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.category,
    required this.location,
    this.lat,
    this.lng,
    this.imageUrls = const [],
    required this.postedById,
    required this.postedByName,
    this.postedByPhoto,
    required this.createdAt,
    this.updatedAt,
    this.viewsCount = 0,
    this.claimsCount = 0,
    this.isApproved = true,
  });

  factory ItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ItemModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      status: ItemStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => ItemStatus.lost,
      ),
      category: ItemCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => ItemCategory.other,
      ),
      location: data['location'] ?? '',
      lat: (data['lat'] as num?)?.toDouble(),
      lng: (data['lng'] as num?)?.toDouble(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      postedById: data['postedById'] ?? '',
      postedByName: data['postedByName'] ?? '',
      postedByPhoto: data['postedByPhoto'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      viewsCount: data['viewsCount'] ?? 0,
      claimsCount: data['claimsCount'] ?? 0,
      isApproved: data['isApproved'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'status': status.name,
        'category': category.name,
        'location': location,
        'lat': lat,
        'lng': lng,
        'imageUrls': imageUrls,
        'postedById': postedById,
        'postedByName': postedByName,
        'postedByPhoto': postedByPhoto,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
        'viewsCount': viewsCount,
        'claimsCount': claimsCount,
        'isApproved': isApproved,
      };

  String get categoryLabel {
    switch (category) {
      case ItemCategory.books:
        return 'Books';
      case ItemCategory.electronics:
        return 'Electronics';
      case ItemCategory.bags:
        return 'Bags';
      case ItemCategory.idCards:
        return 'ID Cards';
      case ItemCategory.keys:
        return 'Keys';
      case ItemCategory.phones:
        return 'Phones';
      case ItemCategory.other:
        return 'Other';
    }
  }

  String get categoryEmoji {
    switch (category) {
      case ItemCategory.books:
        return '📚';
      case ItemCategory.electronics:
        return '💻';
      case ItemCategory.bags:
        return '🎒';
      case ItemCategory.idCards:
        return '🪪';
      case ItemCategory.keys:
        return '🔑';
      case ItemCategory.phones:
        return '📱';
      case ItemCategory.other:
        return '📦';
    }
  }


}

// ============================================================
// CLAIM MODEL
// ============================================================
enum ClaimStatus { pending, approved, rejected }

class ClaimModel {
  final String id;
  final String itemId;
  final String itemTitle;
  final String claimedById;
  final String claimedByName;
  final String message;
  final String? proofUrl;
  final ClaimStatus status;
  final DateTime createdAt;

  ClaimModel({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.claimedById,
    required this.claimedByName,
    required this.message,
    this.proofUrl,
    this.status = ClaimStatus.pending,
    required this.createdAt,
  });

  factory ClaimModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClaimModel(
      id: doc.id,
      itemId: data['itemId'] ?? '',
      itemTitle: data['itemTitle'] ?? '',
      claimedById: data['claimedById'] ?? '',
      claimedByName: data['claimedByName'] ?? '',
      message: data['message'] ?? '',
      proofUrl: data['proofUrl'],
      status: ClaimStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => ClaimStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'itemTitle': itemTitle,
        'claimedById': claimedById,
        'claimedByName': claimedByName,
        'message': message,
        'proofUrl': proofUrl,
        'status': status.name,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  static Object? fromMap(Map<String, dynamic> data, String id) {}
}

// ============================================================
// MESSAGE MODEL
// ============================================================
class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final String? imageUrl;
  final DateTime sentAt;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    this.imageUrl,
    required this.sentAt,
    this.isRead = false,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      content: data['content'] ?? '',
      imageUrl: data['imageUrl'],
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'senderId': senderId,
        'senderName': senderName,
        'content': content,
        'imageUrl': imageUrl,
        'sentAt': Timestamp.fromDate(sentAt),
        'isRead': isRead,
      };
}

class ChatModel {
  final String id;
  final List<String> participantIds;
  final Map<String, String> participantNames;
  final String lastMessage;
  final DateTime lastMessageAt;
  final String? itemId;
  final String? itemTitle;
  final int unreadCount;

  ChatModel({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    required this.lastMessage,
    required this.lastMessageAt,
    this.itemId,
    this.itemTitle,
    this.unreadCount = 0,
  });

  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatModel(
      id: doc.id,
      participantIds: List<String>.from(data['participantIds'] ?? []),
      participantNames:
          Map<String, String>.from(data['participantNames'] ?? {}),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageAt:
          (data['lastMessageAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      itemId: data['itemId'],
      itemTitle: data['itemTitle'],
      unreadCount: data['unreadCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'participantIds': participantIds,
        'participantNames': participantNames,
        'lastMessage': lastMessage,
        'lastMessageAt': Timestamp.fromDate(lastMessageAt),
        'itemId': itemId,
        'itemTitle': itemTitle,
        'unreadCount': unreadCount,
      };
}

// ============================================================
// NOTIFICATION MODEL
// ============================================================
enum NotificationType {
  newItem,
  claimRequest,
  claimApproved,
  claimRejected,
  message,
  itemMatch
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final String? relatedId;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.relatedId,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => NotificationType.newItem,
      ),
      relatedId: data['relatedId'],
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'title': title,
        'body': body,
        'type': type.name,
        'relatedId': relatedId,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  String get emoji {
    switch (type) {
      case NotificationType.newItem:
        return '📢';
      case NotificationType.claimRequest:
        return '✋';
      case NotificationType.claimApproved:
        return '🎉';
      case NotificationType.claimRejected:
        return '❌';
      case NotificationType.message:
        return '💬';
      case NotificationType.itemMatch:
        return '✅';
    }
  }
}
