enum AppEnvironment { local, staging, production }

class ConfigException implements Exception {
  const ConfigException(this.message);

  final String message;

  @override
  String toString() => 'ConfigException: $message';
}

class AppConfig {
  const AppConfig._({required this.environment, required this.gatewayUrl});

  factory AppConfig.fromValues({
    required String environment,
    required String gatewayUrl,
  }) {
    final parsedEnvironment = AppEnvironment.values.asNameMap()[environment];
    if (parsedEnvironment == null) {
      throw const ConfigException(
        'APP_ENV debe ser local, staging o production.',
      );
    }

    final uri = Uri.tryParse(gatewayUrl);
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      throw const ConfigException('GATEWAY_URL debe ser una URL HTTPS.');
    }

    return AppConfig._(environment: parsedEnvironment, gatewayUrl: uri);
  }

  factory AppConfig.fromEnvironment() => AppConfig.fromValues(
    environment: const String.fromEnvironment('APP_ENV'),
    gatewayUrl: const String.fromEnvironment('GATEWAY_URL'),
  );

  final AppEnvironment environment;
  final Uri gatewayUrl;
}
