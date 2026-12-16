import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

/// Firestore access for users, scoped to the signed-in account.
class UserService {
  UserService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'User must be signed in.',
      );
    }
    return uid;
  }

  Future<void> addUser(UserModel user) async {
    final data = user.toMap()..['ownerId'] = _uid;
    if (user.id.isEmpty) {
      await _users.add(data);
    } else {
      await _users.doc(user.id).set(data);
    }
  }

  Future<void> updateUser(UserModel user) async {
    final data = user.toMap()..['ownerId'] = _uid;
    await _users.doc(user.id).update(data);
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
    final snapshot =
        await _users.where('ownerId', isEqualTo: _uid).get();

    final trimmedQuery = query.trim().toLowerCase();
    var users = snapshot.docs
        .map((doc) => UserModel.fromMap(doc.id, doc.data()))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    Iterable<UserModel> filtered = users.where((user) {
      final matchesCategory =
          ageCategory == null || user.ageCategory == ageCategory;
      final matchesQuery = trimmedQuery.isEmpty ||
          user.name.toLowerCase().contains(trimmedQuery) ||
          user.phone.toLowerCase().contains(trimmedQuery);
      return matchesCategory && matchesQuery;
    });

    if (startAfter != null) {
      filtered = filtered.where((user) => user.createdAt.isBefore(startAfter));
    }

    return filtered.take(limit).toList();
  }
}
