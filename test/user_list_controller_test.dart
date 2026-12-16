import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totalx_machine_test/controllers/user_list_controller.dart';
import 'package:totalx_machine_test/core/constants/app_strings.dart';
import 'package:totalx_machine_test/models/user_model.dart';
import 'package:totalx_machine_test/services/user_service.dart';

class FakeUserService implements UserService {
  FakeUserService(this.items);

  final List<UserModel> items;
  bool shouldThrowOffline = false;

  @override
  Future<void> addUser(UserModel user) async {
    items.insert(0, user);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final idx = items.indexWhere((u) => u.id == user.id);
    if (idx != -1) items[idx] = user;
  }

  @override
  Future<void> deleteUser(String id) async {
    items.removeWhere((u) => u.id == id);
  }

  @override
  Future<List<UserModel>> fetchUsers({
    int limit = 10,
    String query = '',
    String? ageCategory,
    DateTime? startAfter,
  }) async {
    if (shouldThrowOffline) {
      throw const SocketException('No internet');
    }

    final q = query.trim().toLowerCase();
    var filtered = items.where((u) {
      final matchesCategory =
          ageCategory == null || u.ageCategory == ageCategory;
      final matchesQuery = q.isEmpty ||
          u.name.toLowerCase().contains(q) ||
          u.phone.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    });

    if (startAfter != null) {
      filtered = filtered.where((u) => u.createdAt.isBefore(startAfter));
    }

    return filtered.take(limit).toList();
  }
}

List<UserModel> _seedUsers(int count) {
  final base = DateTime(2026, 12, 16, 12, 0);
  return List.generate(count, (i) {
    final age = i.isEven ? 30 + i : 60 + i;
    return UserModel(
      id: 'id_$i',
      name: i == 0 ? 'Sam Curren' : 'User $i',
      phone: i == 1 ? '9876500001' : '90000000${i.toString().padLeft(2, '0')}',
      age: age,
      createdAt: base.subtract(Duration(minutes: i)),
    );
  });
}

void main() {
  group('UserListController', () {
    test('paginates 25 users with no duplicates', () async {
      final service = FakeUserService(_seedUsers(25));
      final controller = UserListController(
        service: service,
        checkConnection: () async => true,
      );

      await controller.loadInitial();
      expect(controller.users.length, 10);
      expect(controller.hasMore, isTrue);

      await controller.loadMore();
      expect(controller.users.length, 20);
      expect(controller.hasMore, isTrue);

      await controller.loadMore();
      expect(controller.users.length, 25);
      expect(controller.hasMore, isFalse);

      final ids = controller.users.map((u) => u.id).toSet();
      expect(ids.length, 25);
    });

    test('searches by name (any case) and phone', () async {
      final service = FakeUserService(_seedUsers(15));
      final controller = UserListController(
        service: service,
        checkConnection: () async => true,
      );

      await controller.search('SAM');
      expect(controller.users.length, 1);
      expect(controller.users.first.name, 'Sam Curren');

      await controller.search('98765');
      expect(controller.users.length, 1);
      expect(controller.users.first.phone, '9876500001');

      await controller.search('');
      expect(controller.users.length, 10);
    });

    test('filters by age category alone and combined with search', () async {
      final service = FakeUserService(_seedUsers(10));
      final controller = UserListController(
        service: service,
        checkConnection: () async => true,
      );

      await controller.setFilter(AgeFilter.older);
      expect(controller.users, isNotEmpty);
      expect(controller.users.every((u) => u.age >= 60), isTrue);

      await controller.setFilter(AgeFilter.younger);
      expect(controller.users, isNotEmpty);
      expect(controller.users.every((u) => u.age < 60), isTrue);

      await controller.search('sam');
      expect(controller.users.length, 1);
      expect(controller.users.first.name, 'Sam Curren');
    });

    test('sets friendly no-internet error on SocketException', () async {
      final service = FakeUserService([])..shouldThrowOffline = true;
      final controller = UserListController(
        service: service,
        checkConnection: () async => false,
      );

      await controller.loadInitial();
      expect(controller.error, AppStrings.noInternet);
      expect(controller.users, isEmpty);
    });
  });
}
