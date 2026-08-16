enum AppErrorType { userNotFound, network, timeout, unexpected }

class AppException implements Exception {
  const AppException({required this.type, required this.message});

  final AppErrorType type;
  final String message;

  @override
  String toString() => 'AppException($type): $message';
}
