import 'app_role.dart';

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final AppRole role;
  final String status;
  const AppUser({required this.id, required this.fullName, required this.email, this.phone, required this.role, required this.status});

  bool get isActive => status == 'active';

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    id: m['user_id'] as String,
    fullName: (m['full_name'] ?? '') as String,
    email: (m['email'] ?? '') as String,
    phone: m['phone'] as String?,
    role: AppRole.fromDb((m['role'] ?? 'member') as String),
    status: (m['status'] ?? 'active') as String,
  );
}
