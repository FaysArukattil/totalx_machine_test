import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

enum AgeFilter { all, older, younger }

class UserListController extends ChangeNotifier {
  final List<UserModel> _users = [];
  List<UserModel> get users => List.unmodifiable(_users);

  AgeFilter _filter = AgeFilter.all;
  AgeFilter get filter => _filter;

  Future<void> loadMore() async {
    // Commit 7
  }

  void search(String query) {
    // Commit 8
  }

  void setFilter(AgeFilter filter) {
    // Commit 9
    _filter = filter;
    notifyListeners();
  }
}
