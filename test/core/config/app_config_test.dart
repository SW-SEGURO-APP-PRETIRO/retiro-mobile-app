import 'package:flutter_test/flutter_test.dart';
import 'package:retiro_mobile_app/core/config/app_config.dart';

void main() {
  test('lee un ambiente y una URL válidos', () {
    final config = AppConfig.fromValues(
      environment: 'local',
      gatewayUrl: 'https://localhost:8443',
    );

    expect(config.environment, AppEnvironment.local);
    expect(config.gatewayUrl.port, 8443);
  });

  for (final (name, environment, url) in [
    ('rechaza un ambiente desconocido', 'qa', 'https://localhost'),
    ('rechaza una URL vacía', 'local', ''),
    ('rechaza HTTP sin cifrar', 'local', 'http://localhost'),
  ]) {
    test(name, () {
      expect(
        () => AppConfig.fromValues(environment: environment, gatewayUrl: url),
        throwsA(isA<ConfigException>()),
      );
    });
  }
}
