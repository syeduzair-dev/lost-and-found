// App-wide constants for Lost & Found Campus

class AppConstants {
  // Firebase collection names
  static const String usersCollection         = 'users';
  static const String itemsCollection         = 'items';
  static const String claimsCollection        = 'claims';
  static const String chatsCollection         = 'chats';
  static const String messagesSubcollection   = 'messages';
  static const String notificationsCollection = 'notifications';

  // Storage paths
  static const String itemImagesPath = 'items';
  static const String proofImagesPath = 'proofs';
  static const String avatarsPath = 'avatars';

  // FCM channel
  static const String fcmChannelId   = 'lost_found_channel';
  static const String fcmChannelName = 'Lost & Found';

  // Pagination
  static const int itemsPageSize         = 20;
  static const int notificationsPageSize = 50;
  static const int messagesPageSize      = 50;

  // Validation
  static const int minPasswordLength    = 6;
  static const int maxTitleLength       = 80;
  static const int maxDescriptionLength = 500;
  static const int maxMessageLength     = 1000;
  static const int maxImagesPerItem     = 5;
  static const int maxFileSizeMB        = 5;

  // UI
  static const double cardRadius    = 16.0;
  static const double inputRadius   = 12.0;
  static const double buttonRadius  = 12.0;
  static const double spacing       = 8.0;
  static const double spacingLg     = 16.0;
  static const double spacingXl     = 24.0;

  // Deep link scheme
  static const String deepLinkScheme = 'lostfoundcampus';

  AppConstants._();
}
