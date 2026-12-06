/// Thrown when a request breaks a business rule. [message] is safe to show.
class ServiceException implements Exception {
  const ServiceException(this.message);

  final String message;

  @override
  String toString() => 'ServiceException: $message';
}
