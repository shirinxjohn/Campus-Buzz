class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? userClass; // for students & teachers (optional)

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.userClass,
  });

  /// 🔄 Firestore → Dart
  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      userClass: map['class'], // optional field
    );
  }

  /// 🔄 Dart → Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'class': userClass,
    };
  }

  /// 🧠 Helpers

  bool get isStudent => role == 'student';
  bool get isTeacher => role == 'teacher';
  bool get isOrganizer => role == 'organizer';
}