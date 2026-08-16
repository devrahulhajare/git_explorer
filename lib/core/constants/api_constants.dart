abstract final class ApiConstants {
  static const String baseUrl = 'https://api.github.com';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String acceptHeader = 'application/json';
  static const String userAgent = 'GitExplorer/1.0';

  static const String usersPath = '/users';

  static String userPath(String username) => '$usersPath/$username';

  static String userReposPath(String username) => '$usersPath/$username/repos';
}
