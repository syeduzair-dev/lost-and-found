import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student.dart';

class FirebaseService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Future<void> createStudent({
    required Student student,
    required String password,
    required String selfie,
  }) async {

    final email =
        "${student.id.replaceAll('-', '').toLowerCase()}@stu.smiu.edu.pk";

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await cred.user!.sendEmailVerification();

    await _db.collection("students").doc(cred.user!.uid).set({
      ...student.toMap(),
      "email": email,
      "selfie": selfie,
    });
  }

  bool isVerified() {
    return _auth.currentUser?.emailVerified ?? false;
  }
}