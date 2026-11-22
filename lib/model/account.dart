// ignore_for_file: use_super_parameters

enum Role { user, admin }

/// Base class for everyone who can log in. [User] and [Admin] inherit from it.
/// The password is not here: Firebase Authentication keeps it safe.
/// The id is the Firebase user id.
class Account {
  Account({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  final String id;
  String name;
  final String phone; // also the login id
  final Role role;

  bool get isAdmin => role == Role.admin;

  String get initials => initialsOf(name);

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'role': role.name,
      };

  factory Account.fromJson(String id, Map<String, dynamic> j) {
    final name = (j['name'] as String?) ?? '';
    final phone = (j['phone'] as String?) ?? '';
    if (j['role'] == 'admin') {
      return Admin(id: id, name: name, phone: phone);
    }
    return User(id: id, name: name, phone: phone);
  }
}

/// A customer. Customer actions (book, cancel, ...) live in CafeService.
class User extends Account {
  User({required String id, required String name, required String phone})
      : super(id: id, name: name, phone: phone, role: Role.user);
}

/// The cafe admin. Admin actions live in CafeService.
class Admin extends Account {
  Admin({required String id, required String name, required String phone})
      : super(id: id, name: name, phone: phone, role: Role.admin);
}
