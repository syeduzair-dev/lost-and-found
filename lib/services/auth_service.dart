// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/models.dart';

// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   User? get currentUser => _auth.currentUser;
//   Stream<User?> get authStateChanges => _auth.authStateChanges();

//   // Sign Up
//   Future<UserCredential> signUp({
//     required String email,
//     required String password,
//     required String name,
//     String? studentId,
//     String? department,
//   }) async {
//     final credential = await _auth.createUserWithEmailAndPassword(
//       email: email,
//       password: password,
//     );

//     await credential.user!.updateDisplayName(name);

//     // Create user document in Firestore
//     final userModel = UserModel(
//       uid: credential.user!.uid,
//       name: name,
//       email: email,
//       studentId: studentId,
//       department: department,
//       createdAt: DateTime.now(),
//     );

//     await _firestore
//         .collection('users')
//         .doc(credential.user!.uid)
//         .set(userModel.toMap());

//     return credential;
//   }

//   // Sign In
//   Future<UserCredential> signIn({
//     required String email,
//     required String password,
//   }) async {
//     return await _auth.signInWithEmailAndPassword(
//       email: email,
//       password: password,
//     );
//   }

// Future<void> createTempUser({
//   required String name,
//   required String email,
// }) async {
//   final user = FirebaseAuth.instance.currentUser;

//   await FirebaseFirestore.instance.collection("users").doc(user!.uid).set({
//     "name": name,
//     "email": email,
//     "isVerified": false,
//     "isCompleted": false,
//     "createdAt": DateTime.now(),
//   });
// }
//   // Sign Out
//   Future<void> signOut() async {
//     await _auth.signOut();
//   }

//   // Forgot Password
//   Future<void> sendPasswordResetEmail(String email) async {
//     await _auth.sendPasswordResetEmail(email: email);
//   }

//   // Get User Profile
//   Future<UserModel?> getUserProfile(String uid) async {
//     final doc = await _firestore.collection('users').doc(uid).get();
//     if (doc.exists) return UserModel.fromFirestore(doc);
//     return null;
//   }

//   // Update User Profile
//   Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
//     await _firestore.collection('users').doc(uid).update(data);
//     if (data['name'] != null) {
//       await _auth.currentUser?.updateDisplayName(data['name']);
//     }
//     if (data['photoUrl'] != null) {
//       await _auth.currentUser?.updatePhotoURL(data['photoUrl']);
//     }
//   }

//   // Stream user profile changes
//   Stream<UserModel?> userProfileStream(String uid) {
//     return _firestore
//         .collection('users')
//         .doc(uid)
//         .snapshots()
//         .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
//   }

//   // Update FCM Token
// //   Future<void> updateFcmToken(String uid, String token) async {
// //     await _firestore.collection('users').doc(uid).update({'fcmToken': token});
// //   }
// // }

// Future<void> updateFcmToken(String uid, String token) async {
//   try {
//   await FirebaseFirestore.instance
//       .collection('users')
//       .doc(uid)
//       .set({
//         'fcmToken': token,
//       }, SetOptions(merge: true));
// } catch (e) {
//      print("FCM update error: $e");
// }
// }
// }





import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // =========================================================
  // SIGN UP + EMAIL VERIFICATION (FIXED)
  // =========================================================
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    String? studentId,
    String? department,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;
    await user.updateDisplayName(name);

    // 🔥 SEND EMAIL VERIFICATION
    await user.sendEmailVerification();

    // 🔥 CREATE FIRESTORE USER
    final userModel = UserModel(
      uid: user.uid,
      name: name,
      email: email,
      studentId: studentId,
      department: department,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(userModel.toMap());

    return credential;
  }

  // =========================================================
  // SIGN IN
  // =========================================================
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // =========================================================
  // TEMP USER (FIXED - NO NULL USER ISSUE)
  // =========================================================
  Future<void> createTempUser({
    required String name,
    required String email,
    required String password,
  }) async {
    // 1. Create Firebase user first
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;

    // 2. Send verification email
    await user.sendEmailVerification();

    // 3. Save temp user in Firestore
    await _firestore.collection("users").doc(user.uid).set({
      "uid": user.uid,
      "name": name,
      "email": email,
      "isVerified": false,
      "isCompleted": false,
      "createdAt": DateTime.now(),
    });
  }

  // =========================================================
  // EMAIL VERIFIED CHECK
  // =========================================================
  Future<bool> isEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();
    return user.emailVerified;
  }

  // =========================================================
  // SIGN OUT
  // =========================================================
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // =========================================================
  // PASSWORD RESET
  // =========================================================
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // =========================================================
  // USER PROFILE GET
  // =========================================================
  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromFirestore(doc);
    return null;
  }

  // =========================================================
  // UPDATE USER PROFILE
  // =========================================================
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);

    if (data['name'] != null) {
      await _auth.currentUser?.updateDisplayName(data['name']);
    }

    if (data['photoUrl'] != null) {
      await _auth.currentUser?.updatePhotoURL(data['photoUrl']);
    }
  }

  // =========================================================
  // USER STREAM
  // =========================================================
  Stream<UserModel?> userProfileStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) =>
            doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  // =========================================================
  // FCM TOKEN UPDATE (FIXED STRUCTURE)
  // =========================================================
  Future<void> updateFcmToken(String uid, String token) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'fcmToken': token,
      }, SetOptions(merge: true));
    } catch (e) {
      print("FCM update error: $e");
    }
  }
}