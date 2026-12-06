import 'auth_entities.dart';

abstract class AuthRepository {
  Future<AuthUser> loginCustomer({
    required String identifier,
    required String password,
  });

  Future<AuthUser> registerCustomer(CustomerRegistrationParams params);

  Future<AuthUser> loginMerchant({
    required String identifier,
    required String password,
  });

  Future<AuthUser> onboardMerchant(MerchantOnboardingParams params);

  AuthUser? getStoredUserSync();

  Future<AuthUser?> getStoredUser();

  Future<void> persistUser(AuthUser user);

  Future<void> logout();

  Future<void> forgotPassword({required String email});

  Future<void> resetPassword({
    required String token,
    required String password,
    required String confirmPassword,
    String? email,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });

  Future<String?> refreshToken();

  Future<AuthUser> getProfile();

  Future<AuthUser> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? businessName,
  });

  Future<void> deleteProfile();
}
