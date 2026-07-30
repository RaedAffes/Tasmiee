import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> _saveUserToFirestore(User user, {String? name}) async {
    final ref = _db.collection('users').doc(user.uid);
    final existing = await ref.get();
    final displayName = name ?? user.displayName ?? (user.email?.split('@').first ?? 'مستخدم');
    final now = FieldValue.serverTimestamp();
    if (!existing.exists) {
      await ref.set({
        'name': displayName,
        'email': user.email ?? '',
        'role': 'user',
        'createdAt': now,
        'lastSignIn': now,
      });
    } else {
      await ref.update({'lastSignIn': now});
    }
  }

  Future<UserCredential> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user != null) _saveUserToFirestore(cred.user!);
    return cred;
  }

  Future<UserCredential> signUpWithEmail(
    String email,
    String password, {
    String? name,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user != null) {
      if (name != null) await cred.user!.updateDisplayName(name);
      _saveUserToFirestore(cred.user!, name: name);
    }
    return cred;
  }

  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updateDisplayName(name);
      await _db.collection('users').doc(user.uid).update({'name': name});
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    final provider = GoogleAuthProvider();
    final cred = await _auth.signInWithPopup(provider);
    if (cred.user != null) _saveUserToFirestore(cred.user!);
    return cred;
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String getArabicError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'لا يوجد حساب بهذا البريد الإلكتروني';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'invalid-credential':
        return 'بيانات الدخول غير صحيحة';
      case 'user-disabled':
        return 'هذا الحساب معطل';
      case 'too-many-requests':
        return 'محاولات كثيرة جداً، حاول لاحقاً';
      case 'network-request-failed':
        return 'خطأ في الاتصال بالإنترنت';
      case 'operation-not-allowed':
        return 'طريقة الدخول هذه غير مفعلة';
      case 'popup-closed-by-user':
        return 'تم إغلاق نافذة تسجيل الدخول';
      case 'popup-blocked':
        return 'تم حظر النافذة المنبثقة، فعّل النوافذ المنبثقة للمتصفح';
      default:
        return 'حدث خطأ، حاول مرة أخرى';
    }
  }
}
