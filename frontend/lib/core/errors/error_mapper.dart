import 'package:dio/dio.dart';

/// Converts transport/server errors into something that can be shown to the user.
String describeError(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        return errors.map((e) => e.toString()).join('\n');
      }

      final message = data['message'] ?? data['error'] ?? data['title'];
      if (message != null && message.toString().isNotEmpty) {
        return message.toString();
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server is taking too long to respond. Please try again.';
      case DioExceptionType.connectionError:
        return 'Cannot connect to the server. Check your internet connection and the API address.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          return 'Your session has expired. Please log in again.';
        }
        if (statusCode == 403) {
          return 'You do not have permission to perform this action.';
        }
        if (statusCode == 404) {
          return 'The requested data was not found.';
        }
        return 'The server returned an error${statusCode == null ? '' : ' ($statusCode)'}.';
      case DioExceptionType.badCertificate:
        return 'The server certificate is invalid.';
      case DioExceptionType.unknown:
        return 'Something went wrong. Please try again.';
    }
  }

  if (error is TypeError || error is FormatException) {
    return 'The server returned data in an unexpected format.';
  }

  return 'Something went wrong. Please try again.';
}
