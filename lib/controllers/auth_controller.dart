import 'package:flutter/foundation.dart';

class AuthController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> signInWithGoogle() async {
    // Commit 4
  }

  Future<void> signOut() async {
    // Commit 4
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
