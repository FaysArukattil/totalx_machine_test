import '../models/user_model.dart';

/// Firestore access. Implemented in commits 6 to 9.
class UserService {
  Future<void> addUser(UserModel user) {
    throw UnimplementedError();
  }

  Future<List<UserModel>> fetchUsers({
    int limit = 10,
    String query = '',
    String? ageCategory,
  }) {
    throw UnimplementedError();
  }
}
