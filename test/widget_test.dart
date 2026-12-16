import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:totalx_machine_test/controllers/add_user_controller.dart';
import 'package:totalx_machine_test/core/constants/app_strings.dart';
import 'package:totalx_machine_test/models/user_model.dart';
import 'package:totalx_machine_test/services/storage_service.dart';
import 'package:totalx_machine_test/services/user_service.dart';
import 'package:totalx_machine_test/views/add_user/add_user_dialog.dart';
import 'package:totalx_machine_test/views/home/widgets/user_tile.dart';

class _StubUserService implements UserService {
  @override
  Future<void> addUser(UserModel user) async {}

  @override
  Future<void> updateUser(UserModel user) async {}

  @override
  Future<void> deleteUser(String id) async {}

  @override
  Future<List<UserModel>> fetchUsers({
    int limit = 10,
    String query = '',
    String? ageCategory,
    DateTime? startAfter,
  }) async =>
      [];
}

void main() {
  testWidgets('UserTile displays name, age and phone', (tester) async {
    final user = UserModel(
      id: '1',
      name: 'Anika Saris',
      phone: '9876543210',
      age: 34,
      createdAt: DateTime(2026),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UserTile(user: user),
        ),
      ),
    );

    expect(find.text('Anika Saris'), findsOneWidget);
    expect(find.text('Age: 34'), findsOneWidget);
    expect(find.text('+91 9876543210'), findsOneWidget);
  });

  testWidgets('AddUserDialog validates empty fields on Save', (tester) async {
    final controller = AddUserController(
      userService: _StubUserService(),
      storageService: StorageService(),
      picker: ImagePicker(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AddUserController>.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(body: AddUserDialog()),
        ),
      ),
    );

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
    expect(find.text('Enter a valid age (1-120)'), findsOneWidget);
  });
}
