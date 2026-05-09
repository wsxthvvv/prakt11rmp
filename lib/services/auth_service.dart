import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Stream<User?> authStateChanges() => _auth.authStateChanges();

  static User? get currentUser => _auth.currentUser;

  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    final displayName = name.trim();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password.trim(),
    );

    final user = credential.user;
    if (user == null) return;

    if (displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
      await user.reload();
    }

    await _upsertUserDocument(
      uid: user.uid,
      email: user.email ?? normalizedEmail,
      name: displayName.isNotEmpty
          ? displayName
          : (user.displayName ?? ''),
    );
  }

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    final credential = await _auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password.trim(),
    );
    final user = credential.user;
    if (user == null) return;

    await _upsertUserDocument(
      uid: user.uid,
      email: user.email ?? normalizedEmail,
      name: user.displayName ?? '',
    );
  }

  static Future<void> syncCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _upsertUserDocument(
      uid: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? '',
    );
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }

  static Future<void> _upsertUserDocument({
    required String uid,
    required String email,
    required String name,
  }) async {
    final userDoc = _firestore.collection('users').doc(uid);
    final existing = await userDoc.get();

    final payload = <String, dynamic>{
      'uid': uid,
      'email': email,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (name.isNotEmpty) {
      payload['name'] = name;
    }

    if (!existing.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await userDoc.set(payload, SetOptions(merge: true));
  }
}
