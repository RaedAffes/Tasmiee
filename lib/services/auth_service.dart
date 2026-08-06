import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  GoogleSignIn? _googleSignIn;

  GoogleSignIn get _googleSignInInstance {
    _googleSignIn ??= GoogleSignIn(
      serverClientId: '1038529851638-jickd4oqn5bg1a4319ludb4kiu043eq6.apps.googleusercontent.com',
    );
    return _googleSignIn!;
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> _saveUserToFirestore(User user, {String? name}) async {
    final ref = _db.collection('users').doc(user.uid);
    final existing = await ref.get();
    final displayName = name ?? (user.email?.split('@').first ?? 'مستخدم');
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
    try {
      if (kIsWeb) {
        debugPrint('signInWithGoogle: Web platform, using popup');
        final provider = GoogleAuthProvider();
        final cred = await _auth.signInWithPopup(provider);
        if (cred.user != null) _saveUserToFirestore(cred.user!);
        return cred;
      }

      debugPrint('signInWithGoogle: Native platform, using google_sign_in');
      final googleUser = await _googleSignInInstance.signIn();
      if (googleUser == null) {
        throw Exception('تم إلغاء تسجيل الدخول');
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await _auth.signInWithCredential(credential);
      if (cred.user != null) _saveUserToFirestore(cred.user!);
      return cred;
    } on FirebaseAuthException catch (e, st) {
      debugPrint('signInWithGoogle FirebaseAuthException: ${e.code}');
      debugPrint('signInWithGoogle error message: ${e.message}');
      debugPrint('signInWithGoogle stack trace:');
      debugPrint(st.toString());
      rethrow;
    } on Exception catch (e, st) {
      debugPrint('signInWithGoogle Exception: $e');
      debugPrint('signInWithGoogle stack trace:');
      debugPrint(st.toString());
      rethrow;
    } catch (e, st) {
      debugPrint('signInWithGoogle unknown error: $e');
      debugPrint('signInWithGoogle stack trace:');
      debugPrint(st.toString());
      rethrow;
    }
  }

  Future<void> handleGoogleRedirect() async {
    try {
      debugPrint('handleGoogleRedirect: Starting redirect handling');
      final result = await _auth.getRedirectResult();
      if (result.user != null) {
        debugPrint('handleGoogleRedirect: Success! User: ${result.user!.email}');
        await _saveUserToFirestore(result.user!);
      } else {
        debugPrint('handleGoogleRedirect: No redirect result found');
        if (_auth.currentUser != null) {
          debugPrint('handleGoogleRedirect: Found current user: ${_auth.currentUser!.email}');
          await _saveUserToFirestore(_auth.currentUser!);
        }
      }
    } on FirebaseAuthException catch (e, st) {
      debugPrint('handleGoogleRedirect FirebaseAuthException: ${e.code}');
      debugPrint('handleGoogleRedirect error message: ${e.message}');
      debugPrint('handleGoogleRedirect stack trace:');
      debugPrint(st.toString());
    } on Exception catch (e, st) {
      debugPrint('handleGoogleRedirect Exception: $e');
      debugPrint('handleGoogleRedirect stack trace:');
      debugPrint(st.toString());
    } catch (e, st) {
      debugPrint('handleGoogleRedirect unknown error: $e');
      debugPrint('handleGoogleRedirect stack trace:');
      debugPrint(st.toString());
    }
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// True when the device currently has a usable internet connection.
  Future<bool> isOnline() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// True when the thrown error is clearly a network/connection failure.
  bool isNetworkError(Object error) {
    final s = error.toString().toLowerCase();
    return s.contains('socketexception') ||
        s.contains('failed host lookup') ||
        s.contains('unable to connect') ||
        s.contains('network request failed') ||
        s.contains('network_error') ||
        s.contains('connection failed') ||
        s.contains('timed out') ||
        s.contains('no internet');
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      await _googleSignInInstance.signOut();
    }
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
