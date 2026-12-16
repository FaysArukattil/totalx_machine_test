import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

/// Firestore access for users.
class UserService {
  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> addUser(UserModel user) async {
    if (user.id.isEmpty) {
      await _users.add(user.toMap());
    } else {
      await _users.doc(user.id).set(user.toMap());
    }
  }

  Future<List<UserModel>> fetchUsers({
    int limit = 10,
    String query = '',
    String? ageCategory,
  }) {
    throw UnimplementedError();
  }
}
