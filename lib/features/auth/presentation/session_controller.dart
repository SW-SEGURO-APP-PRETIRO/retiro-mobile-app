import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/session.dart';
import '../domain/user_role.dart';

final sessionProvider = NotifierProvider<SessionController, Session>(
  SessionController.new,
);

/// Sesión solo en memoria. El login real llega en el issue #3.
class SessionController extends Notifier<Session> {
  @override
  Session build() => const SignedOut();

  void startWithRole(String claim) {
    final role = UserRole.fromClaim(claim);
    state = role == null ? const UnsupportedRole() : SignedIn(role);
  }

  void signOut() => state = const SignedOut();
}
