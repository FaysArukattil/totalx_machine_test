import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/network.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

enum AgeFilter { all, older, younger }

class UserListController extends ChangeNotifier {
  UserListController({
    UserService? service,
    Future<bool> Function()? checkConnection,
  })  : _service = service ?? UserService(),
        _checkConnection = checkConnection ?? hasInternetConnection;

  static const int pageSize = 10;

  final UserService _service;
  final Future<bool> Function() _checkConnection;

  final List<UserModel> _users = [];
  List<UserModel> get users => List.unmodifiable(_users);

  String _query = '';
  String get query => _query;

  AgeFilter _filter = AgeFilter.all;
  AgeFilter get filter => _filter;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  String? _error;
  String? get error => _error;

  String? get _ageCategory => switch (_filter) {
        AgeFilter.all => null,
        AgeFilter.older => 'older',
        AgeFilter.younger => 'younger',
      };

  Future<void> loadInitial() async {
    _isLoading = true;
    _error = null;
    _hasMore = true;
    notifyListeners();

    try {
      if (!await _checkConnection()) {
        throw const SocketException('No internet');
      }
      final fetched = await _service.fetchUsers(
        limit: pageSize,
        query: _query,
        ageCategory: _ageCategory,
      );
      _users
        ..clear()
        ..addAll(_deduplicate(fetched));
      _hasMore = fetched.length == pageSize;
    } catch (e) {
      _error = _friendlyError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadInitial();

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    _error = null;
    notifyListeners();

    try {
      if (!await _checkConnection()) {
        throw const SocketException('No internet');
      }
      final cursor = _users.isNotEmpty ? _users.last.createdAt : null;
      final fetched = await _service.fetchUsers(
        limit: pageSize,
        query: _query,
        ageCategory: _ageCategory,
        startAfter: cursor,
      );
      final existingIds = _users.map((u) => u.id).toSet();
      final newUsers =
          fetched.where((user) => !existingIds.contains(user.id)).toList();
      _users.addAll(newUsers);
      _hasMore = fetched.length == pageSize;
    } catch (e) {
      _error = _friendlyError(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    final normalized = query.trim();
    if (_query == normalized) return;
    _query = normalized;
    await loadInitial();
  }

  Future<void> setFilter(AgeFilter filter) async {
    if (_filter == filter) return;
    _filter = filter;
    await loadInitial();
  }

  Future<bool> deleteUser(String id) async {
    try {
      if (!await _checkConnection()) {
        _error = AppStrings.noInternet;
        notifyListeners();
        return false;
      }
      await _service.deleteUser(id);
      _users.removeWhere((u) => u.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  void clear() {
    _users.clear();
    _query = '';
    _filter = AgeFilter.all;
    _error = null;
    _hasMore = true;
    notifyListeners();
  }

  List<UserModel> _deduplicate(List<UserModel> items) {
    final seen = <String>{};
    return items.where((item) => seen.add(item.id)).toList();
  }

  String _friendlyError(Object error) {
    if (error is SocketException) return AppStrings.noInternet;
    if (error is FirebaseException && error.code == 'unavailable') {
      return AppStrings.noInternet;
    }
    return AppStrings.somethingWrong;
  }
}
