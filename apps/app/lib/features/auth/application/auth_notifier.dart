import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_error.dart';
import '../domain/auth_entities.dart';
import '../domain/auth_repository.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({
    required AuthRepository repository,
    this.onLogout,
  }) : _repository = repository,
       super(AuthState(user: repository.getStoredUserSync())) {
    _checkStoredUser();
  }

  final AuthRepository _repository;
  final VoidCallback? onLogout;

  static const String disallowedRoleError =
      'Only customer accounts are allowed to use the mobile app.';

  bool _isAllowedMobileRole(UserRole role) => role == UserRole.customer;

  Future<void> _checkStoredUser() async {
    try {
      final user = await _repository.getStoredUser();
      if (user != null && !_isAllowedMobileRole(user.role)) {
        await logout();
        state = state.copyWith(errorMessage: disallowedRoleError);
        return;
      }
      if (user != null && state.user != user) {
        state = state.copyWith(user: user);
      }
    } catch (e, stackTrace) {
      AppLogger.w(
        'Failed during background checkStoredUser: $e',
        stackTrace: stackTrace,
      );
    }
  }

  String _formatLoginError(Object e) {
    if (e is ApiError && e.statusCode == 401) {
      final msg = e.message.toLowerCase();
      if (msg.contains('session has expired')) {
        return 'Invalid email/phone or password. Please check your credentials and try again.';
      }
    }
    return ApiError.toUserFriendlyMessage(e);
  }

  Future<bool> loginCustomer({
    required String identifier,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final loggedInUser = await _repository.loginCustomer(
        identifier: identifier,
        password: password,
      );
      AuthUser user = await _repository.getStoredUser() ?? loggedInUser;
      try {
        user = await _repository.getProfile();
      } catch (_) {}

      if (!_isAllowedMobileRole(user.role)) {
        await logout();
        state = state.copyWith(
          isLoading: false,
          errorMessage: disallowedRoleError,
        );
        return false;
      }

      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Customer login failed', error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatLoginError(e),
      );
      return false;
    }
  }

  Future<bool> registerCustomer(CustomerRegistrationParams params) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.registerCustomer(params);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Customer registration failed', error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiError.toUserFriendlyMessage(e),
      );
      return false;
    }
  }

  Future<bool> loginMerchant({
    required String identifier,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.loginMerchant(
        identifier: identifier,
        password: password,
      );
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatLoginError(e),
      );
      return false;
    }
  }

  Future<bool> onboardMerchant(MerchantOnboardingParams params) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.onboardMerchant(params);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatLoginError(e),
      );
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.forgotPassword(email: email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Forgot password failed', error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiError.toUserFriendlyMessage(e),
      );
      return false;
    }
  }

  Future<bool> resetPassword({
    required String token,
    required String password,
    required String confirmPassword,
    String? email,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.resetPassword(
        token: token,
        password: password,
        confirmPassword: confirmPassword,
        email: email,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Reset password failed', error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiError.toUserFriendlyMessage(e),
      );
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Change password failed', error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiError.toUserFriendlyMessage(e),
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = const AuthState();
    onLogout?.call();
    try {
      await _repository.logout();
    } catch (e, stackTrace) {
      AppLogger.w('AuthNotifier.logout error: $e', stackTrace: stackTrace);
    }
  }

  Future<AuthUser?> fetchProfile() async {
    try {
      final user = await _repository.getProfile();
      if (!_isAllowedMobileRole(user.role)) {
        await logout();
        state = state.copyWith(errorMessage: disallowedRoleError);
        return null;
      }
      state = state.copyWith(user: user);
      return user;
    } catch (e) {
      AppLogger.w('AuthNotifier.fetchProfile error: $e');
      return state.user;
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? businessName,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      String? firstName;
      String? lastName;
      if (name != null && name.trim().isNotEmpty) {
        final parts = name.trim().split(RegExp(r'\s+'));
        firstName = parts.first;
        lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      }
      final phoneToSend = (phone != null &&
              phone.trim().isNotEmpty &&
              phone.trim() != state.user?.phone)
          ? phone.trim()
          : null;

      final updated = await _repository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phoneToSend,
        businessName: businessName,
      );
      state = state.copyWith(user: updated, isLoading: false);
      return true;
    } catch (e) {
      AppLogger.w('AuthNotifier.updateProfile error: $e');
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<bool> deleteProfile() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.deleteProfile();
      state = const AuthState();
      onLogout?.call();
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Delete profile failed', error: e, stackTrace: stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiError.toUserFriendlyMessage(e),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}
