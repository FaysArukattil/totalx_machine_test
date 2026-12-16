import 'package:flutter/foundation.dart';

class AddUserController extends ChangeNotifier {
  String? _imagePath;
  String? get imagePath => _imagePath;

  Future<void> pickImage() async {
    // Commit 6
  }

  Future<bool> saveUser({
    required String name,
    required String phone,
    required int age,
  }) async {
    // Commit 6
    return false;
  }

  void reset() {
    _imagePath = null;
    notifyListeners();
  }
}
