class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.age,
    required this.createdAt,
    this.ownerId = '',
    this.imagePath,
  });

  final String id;
  final String ownerId;
  final String name;
  final String phone;
  final int age;
  final DateTime createdAt;

  /// File name of the image saved on this device.
  final String? imagePath;

  String get ageCategory => age >= 60 ? 'older' : 'younger';

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      age: map['age'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] as int? ?? 0,
      ),
      imagePath: map['imagePath'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'name': name,
        'nameLower': name.toLowerCase(),
        'phone': phone,
        'age': age,
        'ageCategory': ageCategory,
        'imagePath': imagePath,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };
}
