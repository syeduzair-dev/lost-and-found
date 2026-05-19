# 🔍 Lost & Found Campus

A full-stack **Flutter + Firebase** mobile application for university students to post, find, and claim lost items — with a **React Admin Dashboard** and **Cloud Functions** for push notifications.

---

## 📁 Project Structure

```
lost_found_campus/
├── lib/                        # Flutter mobile app
│   ├── main.dart               # App entry, theme, providers
│   ├── firebase_options.dart   # 🔧 Firebase config (replace values)
│   ├── models/models.dart      # UserModel, ItemModel, ClaimModel…
│   ├── providers/              # Provider state management
│   │   ├── providers.dart      # All providers (combined)
│   │   ├── auth_provider.dart
│   │   ├── items_provider.dart
│   │   ├── chat_provider.dart
│   │   ├── notifications_provider.dart
│   │   └── theme_provider.dart
│   ├── services/               # Firebase service layer
│   │   ├── auth_service.dart
│   │   ├── items_service.dart
│   │   ├── services.dart       # Claims, Chat, Notifications
│   │   └── notification_service.dart
│   ├── screens/                # All app screens
│   │   ├── splash_screen.dart
│   │   ├── main_shell.dart     # Bottom nav + side drawer
│   │   ├── auth/               # Login, Signup, ForgotPassword
│   │   ├── home/               # Dashboard
│   │   ├── items/              # Detail, Post
│   │   ├── claims/             # Claim submission
│   │   ├── chat/               # Chat list + conversation
│   │   ├── notifications/      # Notification feed
│   │   ├── profile/            # Profile + Edit
│   │   ├── search/             # Search + filters
│   │   └── settings/           # Theme, notifications, account
│   ├── widgets/widgets.dart    # Shared UI components
│   └── utils/app_router.dart   # GoRouter navigation
│
├── admin_panel/                # React + Vite admin dashboard
│   ├── src/
│   │   ├── main.jsx            # React entry
│   │   ├── App.jsx             # Routes + auth guard
│   │   ├── firebase.js         # Firebase SDK init
│   │   ├── components/
│   │   │   └── AdminLayout.jsx # Sidebar navigation
│   │   └── pages/
│   │       ├── LoginPage.jsx
│   │       ├── DashboardPage.jsx
│   │       ├── ItemsPage.jsx
│   │       ├── UsersPage.jsx
│   │       ├── ClaimsPage.jsx
│   │       └── ReportsPage.jsx
│   ├── package.json
│   ├── vite.config.js
│   ├── tailwind.config.js
│   └── .env.example            # 🔧 Copy to .env and fill in
│
├── functions/                  # Firebase Cloud Functions
│   └── src/index.ts            # FCM triggers (item/claim/chat)
│
├── firestore.rules             # Firestore security rules
├── storage.rules               # Storage security rules
├── firestore.indexes.json      # Composite indexes
└── firebase.json               # Firebase CLI config
```

---

## 🚀 Setup Guide

### Step 1 — Create Firebase Project

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add project** → name it `lost-found-campus`
3. Enable **Google Analytics** (optional)

### Step 2 — Enable Firebase Services

In your Firebase Console:

| Service | Where |
|---|---|
| Authentication | Build → Authentication → Sign-in method → Email/Password ✅ |
| Firestore | Build → Firestore Database → Create database → Start in **production mode** |
| Storage | Build → Storage → Get started |
| Cloud Messaging | Already enabled by default |
| Functions | Build → Functions (requires Blaze/pay-as-you-go plan) |

### Step 3 — Configure Flutter App

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# In project root
flutterfire configure --project=your-firebase-project-id
```

This auto-generates `lib/firebase_options.dart` with correct values.

Or manually replace placeholders in `lib/firebase_options.dart`.

### Step 4 — Android Setup

1. In Firebase Console → Project Settings → Add Android App
2. Package name: `com.yourcompany.lostfoundcampus` (must match `android/app/build.gradle`)
3. Download `google-services.json` → place in `android/app/`

Update `android/app/build.gradle`:
```gradle
applicationId "com.yourcompany.lostfoundcampus"  // change this
```

### Step 5 — iOS Setup

1. In Firebase Console → Project Settings → Add iOS App
2. Bundle ID: `com.yourcompany.lostfoundcampus`
3. Download `GoogleService-Info.plist` → drag into `ios/Runner/` in Xcode
4. In Xcode: Runner → Signing & Capabilities → add **Push Notifications** + **Background Modes** (Remote notifications)

### Step 6 — Deploy Firestore Rules & Indexes

```bash
# Install Firebase CLI
npm install -g firebase-tools

firebase login
firebase use your-project-id

# Deploy rules and indexes
firebase deploy --only firestore:rules,firestore:indexes,storage
```

### Step 7 — Deploy Cloud Functions

```bash
cd functions
npm install
npm run build

cd ..
firebase deploy --only functions
```

### Step 8 — Run Flutter App

```bash
flutter pub get
flutter run
```

---

## 🌐 Admin Panel Setup

```bash
cd admin_panel
npm install

# Create .env from template
cp .env.example .env
# Edit .env with your Firebase Web config values

# Development
npm run dev

# Production build (deploys to Firebase Hosting)
npm run build
firebase deploy --only hosting
```

### Making a User an Admin

In Firestore Console, find the user document in `users/` collection and set:
```json
{ "isAdmin": true }
```

Or use the Admin Panel Users page → "Make Admin" button.

---

## 🗄️ Firestore Data Schema

```
users/{uid}
  name, email, photoUrl, department, studentId, phone
  postsCount, claimsCount, resolvedCount, isAdmin, fcmToken
  createdAt

items/{itemId}
  title, description, status (lost|found|claimed|resolved)
  category (books|electronics|bags|idCards|keys|phones|other)
  location, imageUrls[], postedById, postedByName, postedByPhoto
  viewsCount, claimsCount, isApproved, createdAt, updatedAt

claims/{claimId}
  itemId, itemTitle, claimedById, claimedByName
  message, proofUrl, status (pending|approved|rejected)
  createdAt

chats/{chatId}
  participantIds[], participantNames{uid→name}
  lastMessage, lastMessageAt, itemId, itemTitle, unreadCount

  messages/{msgId}
    senderId, senderName, content, imageUrl, sentAt, isRead

notifications/{notifId}
  userId, title, body, type, relatedId, isRead, createdAt
```

---

## 📱 App Screens

| Screen | Route | Description |
|---|---|---|
| Splash | `/splash` | Animated logo, auto-redirects |
| Login | `/auth/login` | Email/password sign in |
| Sign Up | `/auth/signup` | New account with student ID |
| Forgot Password | `/auth/forgot-password` | Email reset link |
| Home | `/home` | Feed, categories, search bar, FAB |
| Search | `/search` | Live search with status/category filters |
| Item Detail | `/item/:id` | Photos, description, claim/chat buttons |
| Post Item | `/post-item` | Lost/Found toggle, image upload |
| Claim | `/claim/:itemId` | Message + proof attachment |
| Chat List | `/chat` | All conversations |
| Chat | `/chat/:chatId` | Real-time messaging |
| Notifications | `/notifications` | Notification feed with mark-all-read |
| Profile | `/profile` | Stats, posts tab, claims tab |
| Edit Profile | `/profile/edit` | Avatar upload + fields |
| Settings | `/settings` | Dark mode, notification toggles, logout |

---

## 🔔 Push Notifications (Cloud Functions)

| Trigger | Who gets notified |
|---|---|
| New item posted | Poster (confirmation) + users with matching items |
| New claim submitted | Item owner |
| Claim approved | Claimant |
| Claim rejected | Claimant |
| New chat message | Recipient(s) |
| Daily cleanup | Removes read notifications > 30 days old |

---

## 🛡️ Security

- Firestore rules enforce ownership — users can only edit their own data
- Admins have elevated read/write on all collections
- Storage rules limit file size (5MB) and type (images/PDF only)
- Admin panel checks `isAdmin: true` in Firestore before granting access
- FCM tokens are refreshed on each login and cleared when stale

---

## 🧪 Local Development with Emulators

```bash
firebase emulators:start --only firestore,storage,auth,functions

# In flutter app, add to main() before Firebase.initializeApp():
FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
```

---

## 📦 Key Dependencies

### Flutter
| Package | Purpose |
|---|---|
| `firebase_core` + suite | Firebase SDK |
| `provider` | State management |
| `go_router` | Navigation |
| `cached_network_image` | Image caching |
| `image_picker` | Camera/gallery |
| `shared_preferences` | Local settings |
| `timeago` | Relative timestamps |
| `google_fonts` | DM Sans font |
| `shimmer` | Loading skeletons |

### Admin Panel
| Package | Purpose |
|---|---|
| `react` + `vite` | UI framework + build |
| `firebase` JS SDK | Firestore, Auth, Storage |
| `react-router-dom` | Routing |
| `recharts` | Charts/graphs |
| `tailwindcss` | Styling |
| `date-fns` | Date formatting |

---

## 🤝 Contributing

1. Fork the repo
2. Create feature branch: `git checkout -b feature/your-feature`
3. Commit: `git commit -m 'Add your feature'`
4. Push and open a Pull Request

---

**Lost & Found Campus** · Built with Flutter + Firebase · MIT License
