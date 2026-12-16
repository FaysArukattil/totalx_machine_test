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
    DateTime? startAfter,
  }) async {
    Query<Map<String, dynamic>> ref =
        _users.orderBy('createdAt', descending: true);

    final trimmedQuery = query.trim().toLowerCase();
    if (trimmedQuery.isNotEmpty) {
      final snapshot = await ref.get();
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.id, doc.data()))
          .where((user) =>
              user.name.toLowerCase().contains(trimmedQuery) ||
              user.phone.toLowerCase().contains(trimmedQuery))
          .toList();
    }

    if (startAfter != null) {
      ref = ref.startAfter([startAfter.millisecondsSinceEpoch]);
    }

    final snapshot = await ref.limit(limit).get();
    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.id, doc.data()))
        .toList();
  }
}
