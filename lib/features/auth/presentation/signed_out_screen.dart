import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/app_config_provider.dart';
import '../domain/user_role.dart';
import 'session_controller.dart';

class SignedOutScreen extends ConsumerWidget {
  const SignedOutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final environment = ref.watch(appConfigProvider).environment;
    final showMock = kDebugMode && environment == AppEnvironment.local;
    final session = ref.read(sessionProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Retiro Escolar Seguro')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('El inicio de sesión estará disponible pronto.'),
          if (showMock) ...[
            const SizedBox(height: 24),
            const Text('MOCK de desarrollo: no es un inicio de sesión real.'),
            for (final claim in [
              ...UserRole.values.map((role) => role.claim),
              'ADMIN_ESCOLAR',
            ])
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FilledButton(
                  onPressed: () => session.startWithRole(claim),
                  child: Text('Entrar como $claim'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
