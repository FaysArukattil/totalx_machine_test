import 'package:flutter_test/flutter_test.dart';
import 'package:totalx_machine_test/models/user_model.dart';

void main() {
  group('UserModel', () {
    UserModel makeUser(int age) => UserModel(
          id: 'u1',
          name: 'Martin Dokidis',
          phone: '9876543210',
          age: age,
          createdAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
          imagePath: 'photo.jpg',
        );

    test('ageCategory treats 60 and above as older and below 60 as younger',
        () {
      expect(makeUser(59).ageCategory, 'younger');
      expect(makeUser(60).ageCategory, 'older');
      expect(makeUser(61).ageCategory, 'older');
    });

    test('toMap and fromMap round-trip preserves fields', () {
      final original = makeUser(60);
      final map = original.toMap();

      expect(map['name'], 'Martin Dokidis');
      expect(map['nameLower'], 'martin dokidis');
      expect(map['phone'], '9876543210');
      expect(map['age'], 60);
      expect(map['ageCategory'], 'older');
      expect(map['imagePath'], 'photo.jpg');
      expect(map['createdAt'], 1700000000000);

      final restored = UserModel.fromMap('u1', map);
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.phone, original.phone);
      expect(restored.age, original.age);
      expect(restored.createdAt, original.createdAt);
      expect(restored.imagePath, original.imagePath);
    });
  });
}
