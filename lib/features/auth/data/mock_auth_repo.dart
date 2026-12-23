import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/security/rbac_permissions.dart';
import 'package:eurocloud/features/auth/data/auth_repo.dart';
import 'package:eurocloud/features/auth/data/user_model.dart';

class MockAuthRepo implements AuthRepo {
  UserProfile _profile = const UserProfile(
    initials: 'TM',
    fullName: 'Tariq Al-Mansour',
    gender: 'Male',
    email: 't.almansour@eurocloud.app',
    phone: '+90 538 412 8890',
    roleLabel: 'Branch Manager',
    joinedLabel: 'Joined since Mar 2021',
  );

  static const List<SavedAccount> defaultAccounts = [
    SavedAccount(
      id: 'rohin-main',
      initials: 'DR',
      name: 'دلو شركة روهين',
      email: 'testd@freetrial.eurocloud.app',
      role: ErpRole.branchManager,
      defaultBranch: 'Aleppo HQ • USD',
      isRtlName: true,
    ),
    SavedAccount(
      id: 'rohin-ist',
      initials: 'RI',
      name: 'Rohin Treasury — Istanbul',
      email: 'istanbul@rohin.eurocloud.app',
      role: ErpRole.treasuryLead,
      defaultBranch: 'Istanbul Desk • TRY',
    ),
    SavedAccount(
      id: 'alnoor-dam',
      initials: 'AN',
      name: 'شركة النور للصرافة — دمشق',
      email: 'damascus@alnoor.eurocloud.app',
      role: ErpRole.fxSupervisor,
      defaultBranch: 'Damascus Hub • SYP',
      isRtlName: true,
    ),
  ];

  @override
  List<SavedAccount> getSavedAccounts() => defaultAccounts;

  @override
  UserProfile getActiveProfile() => _profile;

  @override
  Future<bool> verifyPin(String pin) async {
    return pin == AppConfig.demoPin || pin == '1234';
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    _profile = profile;
    return _profile;
  }
}
