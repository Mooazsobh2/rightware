class AppConfig {
  final String baseUrl;
  final String deviceKind;
  final String secretKey;

  const AppConfig({
    required this.baseUrl,
    required this.deviceKind,
    required this.secretKey,
  });

  static Future<AppConfig> load() async {
    final baseUrl = const String.fromEnvironment(
      'BASE_URL',
      defaultValue: 'https://api.orianosy.com',
    );
    final deviceKind =
        const String.fromEnvironment('DEVICE_KIND', defaultValue: 'mobile');
    final secretKey = const String.fromEnvironment('SECRET_KEY');

    return AppConfig(
      baseUrl: baseUrl,
      deviceKind: deviceKind,
      secretKey: secretKey,
    );
  }
}
