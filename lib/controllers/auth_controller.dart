import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

enum AuthResult { success, cancelled, failed }

class AuthController extends ChangeNotifier {
  AuthController({AuthService? service}) : _service = service ?? AuthService();

  final AuthService _service;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Stream<User?> get authStateChanges => _service.authStateChanges;
  User? get currentUser => _service.currentUser;

  Future<AuthResult> signInWithGoogle() async {
    if (_isLoading) return AuthResult.cancelled;
    _setLoading(true);
    try {
      final user = await _service.signInWithGoogle();
      return user == null ? AuthResult.cancelled : AuthResult.success;
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      return AuthResult.failed;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() => _service.signOut();

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
