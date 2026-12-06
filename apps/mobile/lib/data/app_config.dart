class AppConfig({
  required final String apiMinVersion,
  required final String privacyPolicyUrl,
}) {
  static const consoleDiagnosticsEnabled = bool.fromEnvironment('CONSOLE_DIAGNOSTICS');

  factory defaults() => AppConfig(
    apiMinVersion: '0.14.0',
    privacyPolicyUrl: 'https://tomwyr.github.io/remote-rift/privacy/',
  );
}
