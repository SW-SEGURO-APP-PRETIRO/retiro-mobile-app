import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/domain/session.dart';
import '../features/auth/domain/user_role.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/auth/presentation/signed_out_screen.dart';
import '../features/auth/presentation/unsupported_role_screen.dart';
import '../features/caregiver/presentation/caregiver_home_screen.dart';
import '../features/guard/presentation/guard_home_screen.dart';
import '../features/parent/presentation/parent_home_screen.dart';

abstract final class Routes {
  static const signedOut = '/sin-sesion';
  static const unsupported = '/no-soportado';
  static const parent = '/padre';
  static const guard = '/guardia';
  static const caregiver = '/cuidador';
}

String homeFor(Session session) => switch (session) {
  SignedOut() => Routes.signedOut,
  UnsupportedRole() => Routes.unsupported,
  SignedIn(:final role) => switch (role) {
    UserRole.parent => Routes.parent,
    UserRole.guard => Routes.guard,
    UserRole.caregiver => Routes.caregiver,
  },
};

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: Routes.signedOut,
    refreshListenable: refresh,
    redirect: (context, state) {
      final home = homeFor(ref.read(sessionProvider));
      final location = state.matchedLocation;
      final allowed = location == home || location.startsWith('$home/');
      return allowed ? null : home;
    },
    routes: [
      GoRoute(
        path: Routes.signedOut,
        builder: (_, _) => const SignedOutScreen(),
      ),
      GoRoute(
        path: Routes.unsupported,
        builder: (_, _) => const UnsupportedRoleScreen(),
      ),
      GoRoute(path: Routes.parent, builder: (_, _) => const ParentHomeScreen()),
      GoRoute(path: Routes.guard, builder: (_, _) => const GuardHomeScreen()),
      GoRoute(
        path: Routes.caregiver,
        builder: (_, _) => const CaregiverHomeScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
