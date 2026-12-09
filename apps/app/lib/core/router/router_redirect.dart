import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/auth_entities.dart';

/// Validates that a post-authentication redirect target is a safe in-app route.
bool isSafePostAuthRedirect(String? target, {required bool isMerchant}) {
  if (target == null || target.isEmpty) return false;
  if (!target.startsWith('/') || target.startsWith('//')) return false;

  final path = Uri.tryParse(target)?.path ?? target;
  const authPaths = {
    '/splash',
    '/login',
    '/login/customer',
    '/login/merchant',
    '/register',
    '/register/customer',
    '/forgot-password',
    '/reset-password',
  };
  if (authPaths.contains(path)) return false;

  final isMerchantTarget = path == '/merchant' || path.startsWith('/merchant/');
  if (isMerchantTarget && !isMerchant) return false;
  return true;
}

/// Top-level router redirect logic that handles route guarding,
/// public route access, role-based portal enforcement, and auth redirects.
String? appRouterRedirect(
  BuildContext context,
  GoRouterState state,
  AuthState auth,
) {
  final loc = state.matchedLocation;

  final isPublicRoute = loc == '/splash' ||
      loc == '/login' ||
      loc == '/login/customer' ||
      loc == '/login/merchant' ||
      loc == '/register' ||
      loc == '/register/customer' ||
      loc == '/merchants/onboarding' ||
      loc == '/forgot-password' ||
      loc == '/reset-password' ||
      loc == '/about' ||
      loc == '/terms' ||
      loc == '/privacy' ||
      loc == '/home' ||
      loc == '/shop' ||
      loc == '/cart' ||
      loc == '/merchants' ||
      loc.startsWith('/merchants/') ||
      loc.startsWith('/product/') ||
      loc.startsWith('/categories/') ||
      loc == '/community' ||
      loc.startsWith('/community/');

  if (!auth.isAuthenticated) {
    if (!isPublicRoute) {
      final target = Uri.encodeComponent(state.uri.toString());
      if (loc == '/merchant' || loc.startsWith('/merchant/')) {
        return '/login/merchant?redirect=$target';
      }
      return '/login?redirect=$target';
    }
    return null;
  }

  final isMerchantPortal =
      loc == '/merchant' || loc.startsWith('/merchant/');
  if (isMerchantPortal && !auth.isMerchant) {
    return '/home?denied=merchant';
  }

  final isAuthScreen = loc == '/login' ||
      loc == '/login/customer' ||
      loc == '/login/merchant' ||
      loc == '/register' ||
      loc == '/register/customer';

  if (isAuthScreen) {
    final redirect = state.uri.queryParameters['redirect'];
    if (isSafePostAuthRedirect(redirect, isMerchant: auth.isMerchant)) {
      return redirect;
    }
    if (auth.isMerchant) return '/merchant';
    return '/home';
  }

  return null;
}
