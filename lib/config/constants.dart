// lib/config/constants.dart
class Constants {
  Constants._();

  static const String apiBaseUrl = 'http://localhost:8080/api/v1';
  static const int connectTimeoutSeconds = 10;
  static const int receiveTimeoutSeconds = 10;
  static const int defaultPageSize = 20;
  static const int otpLength = 6;
  static const int otpResendSeconds = 60;
}
