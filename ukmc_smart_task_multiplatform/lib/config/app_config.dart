class AppConfig {
  AppConfig._();

  static const String appName = 'UKMC Smart Task';

  static const String appVersion = '1.0.0';

  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const Duration requestTimeout = Duration(seconds: 15);

  static const double navigationBreakpoint = 800;

  static const double dashboardColumnsBreakpoint = 900;

  static const double taskColumnsBreakpoint = 1000;

  static const double statisticsBreakpoint = 1000;

  static Uri buildTaskEndpoint({String? baseUrl, int? id}) {
    final String configuredUrl = (baseUrl ?? apiBaseUrl).trim();

    if (configuredUrl.isEmpty) {
      throw const FormatException('API_BASE_URL belum dikonfigurasi.');
    }

    final Uri? parsed = Uri.tryParse(configuredUrl);

    if (parsed == null ||
        !parsed.hasAuthority ||
        parsed.host.isEmpty ||
        parsed.userInfo.isNotEmpty ||
        parsed.hasQuery ||
        parsed.hasFragment ||
        (parsed.scheme != 'http' && parsed.scheme != 'https')) {
      throw const FormatException('API_BASE_URL tidak valid.');
    }

    const bool isRelease = bool.fromEnvironment('dart.vm.product');

    if (isRelease && parsed.scheme != 'https') {
      throw const FormatException('Release build wajib menggunakan API HTTPS.');
    }

    if (id != null && id <= 0) {
      throw const FormatException('ID task tidak valid.');
    }

    final String cleanPath = parsed.path.replaceFirst(RegExp(r'/+$'), '');

    return parsed.replace(
      path: '$cleanPath/tasks.php',
      queryParameters: id == null
          ? null
          : <String, String>{'id': id.toString()},
    );
  }
}
