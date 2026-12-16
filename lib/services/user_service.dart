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

  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.id).update(user.toMap());
  }

  Future<void> deleteUser(String id) async {
    await _users.doc(id).delete();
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
    if (trimmedQuery.isEmpty && ageCategory == null) {
      if (startAfter != null) {
        ref = ref.startAfter([startAfter.millisecondsSinceEpoch]);
      }
      final snapshot = await ref.limit(limit).get();
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.id, doc.data()))
          .toList();
    }

    final snapshot = await ref.get();
    var users = snapshot.docs
        .map((doc) => UserModel.fromMap(doc.id, doc.data()))
        .where((user) {
          final matchesCategory =
              ageCategory == null || user.ageCategory == ageCategory;
          final matchesQuery = trimmedQuery.isEmpty ||
              user.name.toLowerCase().contains(trimmedQuery) ||
              user.phone.toLowerCase().contains(trimmedQuery);
          return matchesCategory && matchesQuery;
        });

    if (startAfter != null) {
      users = users.where((user) => user.createdAt.isBefore(startAfter));
    }

    return users.take(limit).toList();
  }
}
