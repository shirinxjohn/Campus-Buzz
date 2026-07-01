import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 🔄 Auth state stream (used in main.dart if needed)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// 🔐 LOGIN
  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// 🆕 SIGNUP (creates Firestore user)
  Future<void> signup(
      String email, String password, String role, String name,
      {String? userClass}) async {
    try {
      final res = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = res.user!.uid;

      /// Save user in Firestore
      await _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'role': role,
        'class': userClass, // optional (used for teacher/student)
      });
    } on FirebaseAuthException catch (e) {
      print("AUTH ERROR CODE: ${e.code}");
      print("AUTH ERROR MESSAGE: ${e.message}");
      throw e.message ?? "Auth error";
    }
  }

  /// 🚪 LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// 👤 Get current user model (USED IN main.dart)
  Future<UserModel?> getCurrentUserModel() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    final doc = await _db.collection('users').doc(user.uid).get();

    if (!doc.exists || doc.data() == null) return null;

    return UserModel.fromMap(user.uid, doc.data()!);
  }

  /// 🔑 Change password
  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;

    if (user == null) throw "User not logged in";

    await user.updatePassword(newPassword);
  }

  /// ❌ Error handler (clean messages)
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return "Invalid email format";
      case 'user-not-found':
        return "User not found";
      case 'wrong-password':
        return "Incorrect password";
      case 'email-already-in-use':
        return "Email already registered";
      case 'weak-password':
        return "Password should be at least 6 characters";
      default:
        return "Authentication error: ${e.message}";
    }
  }
}