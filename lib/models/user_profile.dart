class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.employeeId,
    required this.joinedDate,
    this.avatarInitials,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final String department;
  final String employeeId;
  final DateTime joinedDate;
  final String? avatarInitials;

  String get firstName => fullName.split(' ').first;

  String get initials {
    if (avatarInitials != null) return avatarInitials!;
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }
}
