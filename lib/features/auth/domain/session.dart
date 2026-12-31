import 'user_role.dart';

sealed class Session {
  const Session();
}

final class SignedOut extends Session {
  const SignedOut();
}

final class SignedIn extends Session {
  const SignedIn(this.role);

  final UserRole role;
}

final class UnsupportedRole extends Session {
  const UnsupportedRole();
}
