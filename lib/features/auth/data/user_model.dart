import 'package:eurocloud/core/security/rbac_permissions.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class SavedAccount {
  const SavedAccount({
    required this.id,
    required this.initials,
    required this.name,
    required this.email,
    required this.role,
    required this.defaultBranch,
    this.isRtlName = false,
  });

  final String id;
  final String initials;
  final String name;
  final String email;
  final ErpRole role;
  final String defaultBranch;
  final bool isRtlName;
}

@immutable
class UserProfile {
  const UserProfile({
    required this.initials,
    required this.fullName,
    required this.gender,
    required this.email,
    required this.phone,
    required this.roleLabel,
    required this.joinedLabel,
  });

  final String initials;
  final String fullName;
  final String gender;
  final String email;
  final String phone;
  final String roleLabel;
  final String joinedLabel;

  UserProfile copyWith({
    String? initials,
    String? fullName,
    String? gender,
    String? email,
    String? phone,
    String? roleLabel,
    String? joinedLabel,
  }) {
    return UserProfile(
      initials: initials ?? this.initials,
      fullName: fullName ?? this.fullName,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      roleLabel: roleLabel ?? this.roleLabel,
      joinedLabel: joinedLabel ?? this.joinedLabel,
    );
  }
}
