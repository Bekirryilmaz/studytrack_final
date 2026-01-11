import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user != null) {
        await _firestore.collection('users').doc(result.user!.uid).set({
          'name': name,
          'email': email,
          'profilePic': null,
          'dailyGoalMin': 120,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.contains('email-already-in-use')) {
        return 'Bu email adresi zaten kullanılıyor.';
      } else if (errorMsg.contains('weak-password')) {
        return 'Şifre çok zayıf. En az 6 karakter olmalı.';
      } else if (errorMsg.contains('invalid-email')) {
        return 'Geçersiz email adresi.';
      }
      return 'Kayıt başarısız: $errorMsg';
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.contains('user-not-found') || errorMsg.contains('INVALID_LOGIN_CREDENTIALS')) {
        return 'Bu e-posta ile kayıtlı kullanıcı bulunamadı.';
      } else if (errorMsg.contains('wrong-password')) {
        return 'E-posta veya şifre hatalı. Lütfen tekrar deneyin.';
      } else if (errorMsg.contains('invalid-credential') || errorMsg.contains('INVALID_LOGIN_CREDENTIALS')) {
        return 'E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.';
      } else if (errorMsg.contains('user-disabled')) {
        return 'Bu hesap devre dışı bırakılmış. Destek ile iletişime geçin.';
      } else if (errorMsg.contains('too-many-requests')) {
        return 'Çok fazla başarısız deneme. Lütfen birkaç dakika bekleyin.';
      } else if (errorMsg.contains('network-request-failed')) {
        return 'İnternet bağlantınızı kontrol edin.';
      }
      return 'Giriş yapılamadı. Lütfen tekrar deneyin.';
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      return 'Şifre sıfırlama başarısız: $e';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _handleAuthError(String code) {
    switch (code) {
      case 'weak-password':
        return 'Şifre çok zayıf. En az 6 karakter olmalı.';
      case 'email-already-in-use':
        return 'Bu e-posta adresi zaten kullanılıyor.';
      case 'invalid-email':
        return 'Geçersiz e-posta adresi formatı.';
      case 'user-not-found':
        return 'Bu e-posta ile kayıtlı kullanıcı bulunamadı.';
      case 'wrong-password':
        return 'E-posta veya şifre hatalı. Lütfen tekrar deneyin.';
      case 'invalid-credential':
        return 'E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.';
      case 'user-disabled':
        return 'Bu hesap devre dışı bırakılmış. Destek ile iletişime geçin.';
      case 'too-many-requests':
        return 'Çok fazla başarısız deneme. Lütfen birkaç dakika bekleyin.';
      case 'network-request-failed':
        return 'İnternet bağlantınızı kontrol edin.';
      default:
        return 'Giriş yapılamadı. Lütfen tekrar deneyin.';
    }
  }
}
