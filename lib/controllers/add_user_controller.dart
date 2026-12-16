import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/network.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';

class AddUserController extends ChangeNotifier {
  AddUserController({
    UserService? userService,
    StorageService? storageService,
    ImagePicker? picker,
    Future<bool> Function()? checkConnection,
  })  : _userService = userService ?? UserService(),
        _storageService = storageService ?? StorageService(),
        _picker = picker ?? ImagePicker(),
        _checkConnection = checkConnection ?? hasInternetConnection;

  final UserService _userService;
  final StorageService _storageService;
  final ImagePicker _picker;
  final Future<bool> Function() _checkConnection;

  String? _imagePath;
  String? get imagePath => _imagePath;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _error;
  String? get error => _error;

  Future<void> pickImage(ImageSource source) async {
    if (_isSaving) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (picked != null) {
        _imagePath = picked.path;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Image pick error: $e');
    }
  }

  Future<bool> saveUser({
    required String name,
    required String phone,
    required int age,
    UserModel? existingUser,
  }) async {
    if (_isSaving) return false;
    _error = null;
    _setSaving(true);
    try {
      if (!await _checkConnection()) {
        _error = AppStrings.noInternet;
        return false;
      }

      String? savedFileName = existingUser?.imagePath;
      if (_imagePath != null) {
        savedFileName = await _storageService.saveImage(_imagePath!);
      }

      if (existingUser != null) {
        final updated = UserModel(
          id: existingUser.id,
          ownerId: existingUser.ownerId,
          name: name.trim(),
          phone: phone.trim(),
          age: age,
          createdAt: existingUser.createdAt,
          imagePath: savedFileName,
        );
        await _userService.updateUser(updated);
      } else {
        final user = UserModel(
          id: '',
          name: name.trim(),
          phone: phone.trim(),
          age: age,
          createdAt: DateTime.now(),
          imagePath: savedFileName,
        );
        await _userService.addUser(user);
      }
      return true;
    } catch (e) {
      debugPrint('Save user error: $e');
      _error = AppStrings.somethingWrong;
      return false;
    } finally {
      _setSaving(false);
    }
  }

  void reset() {
    _imagePath = null;
    _isSaving = false;
    _error = null;
    notifyListeners();
  }

  void _setSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }
}
