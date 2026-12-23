import 'package:eurocloud/features/auth/data/user_model.dart';

abstract interface class AuthRepo {
  List<SavedAccount> getSavedAccounts();
  UserProfile getActiveProfile();
  Future<bool> verifyPin(String pin);
  Future<UserProfile> updateProfile(UserProfile profile);
}
