import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retiro_mobile_app/app/app.dart';
import 'package:retiro_mobile_app/app/router.dart';
import 'package:retiro_mobile_app/core/config/app_config.dart';
import 'package:retiro_mobile_app/core/config/app_config_provider.dart';
import 'package:retiro_mobile_app/features/auth/domain/session.dart';
import 'package:retiro_mobile_app/features/auth/domain/user_role.dart';
import 'package:retiro_mobile_app/features/auth/presentation/session_controller.dart';

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  String environment = 'local',
}) async {
  final config = AppConfig.fromValues(
    environment: environment,
    gatewayUrl: 'https://localhost:8443',
  );
  final container = ProviderContainer(
    overrides: [appConfigProvider.overrideWithValue(config)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RetiroApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

const protectedRoutes = [Routes.parent, Routes.guard, Routes.caregiver];

void main() {
  for (final role in UserRole.values) {
    testWidgets('${role.claim} solo accede a su área', (tester) async {
      final container = await pumpApp(tester);
      final router = container.read(routerProvider);
      final home = homeFor(SignedIn(role));

      await tester.tap(find.text('Entrar como ${role.claim}'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, home);

      for (final route in [
        ...protectedRoutes,
        Routes.signedOut,
        Routes.unsupported,
      ]) {
        router.go(route);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, home);
      }

      await tester.tap(find.byTooltip('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.signedOut);
    });
  }

  testWidgets('sin sesión no accede a ninguna área', (tester) async {
    final container = await pumpApp(tester);
    final router = container.read(routerProvider);

    for (final route in protectedRoutes) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.signedOut);
    }
  });

  testWidgets('un rol administrativo se rechaza', (tester) async {
    final container = await pumpApp(tester);
    final router = container.read(routerProvider);

    container.read(sessionProvider.notifier).startWithRole('ADMIN_SISTEMA');
    await tester.pumpAndSettle();
    router.go(Routes.parent);
    await tester.pumpAndSettle();

    expect(router.state.uri.path, Routes.unsupported);
    expect(find.text('Tu rol no tiene acceso a la app móvil.'), findsOneWidget);
  });

  for (final environment in ['local', 'staging', 'production']) {
    testWidgets('selector mock en $environment', (tester) async {
      await pumpApp(tester, environment: environment);

      expect(
        find.text('Entrar como PADRE'),
        environment == 'local' ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('muestra el error de configuración', (tester) async {
    await tester.pumpWidget(const ConfigErrorApp(message: 'Falta la URL.'));

    expect(find.textContaining('Falta la URL.'), findsOneWidget);
  });
}
