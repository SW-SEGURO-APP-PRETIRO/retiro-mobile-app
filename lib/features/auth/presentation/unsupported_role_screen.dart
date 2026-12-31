import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_controller.dart';

class UnsupportedRoleScreen extends ConsumerWidget {
  const UnsupportedRoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tu rol no tiene acceso a la app móvil.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.read(sessionProvider.notifier).signOut(),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
