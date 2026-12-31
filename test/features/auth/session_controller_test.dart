import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retiro_mobile_app/features/auth/domain/session.dart';
import 'package:retiro_mobile_app/features/auth/domain/user_role.dart';
import 'package:retiro_mobile_app/features/auth/presentation/session_controller.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  Session session() => container.read(sessionProvider);
  SessionController controller() => container.read(sessionProvider.notifier);

  test('inicia sin sesión', () {
    expect(session(), isA<SignedOut>());
  });

  for (final role in UserRole.values) {
    test('acepta ${role.claim}', () {
      controller().startWithRole(role.claim);

      expect(session(), isA<SignedIn>().having((s) => s.role, 'role', role));
    });
  }

  for (final claim in ['ADMIN_SISTEMA', 'ADMIN_ESCOLAR', 'CUIDADOR_TEMPORAL']) {
    test('rechaza $claim', () {
      controller().startWithRole(claim);

      expect(session(), isA<UnsupportedRole>());
    });
  }

  test('cierra la sesión', () {
    controller().startWithRole('PADRE');
    controller().signOut();

    expect(session(), isA<SignedOut>());
  });
}
