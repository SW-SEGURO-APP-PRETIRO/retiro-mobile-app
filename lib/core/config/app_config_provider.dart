import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config.dart';

/// Se sobrescribe al arrancar la app.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('Falta configurar appConfigProvider.'),
);
