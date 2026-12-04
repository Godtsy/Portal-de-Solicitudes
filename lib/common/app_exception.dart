final class AppException implements Exception {
  const AppException({required this.messageKey});

  final String messageKey;

  @override
  String toString() => 'AppException(messageKey: $messageKey)';
}
