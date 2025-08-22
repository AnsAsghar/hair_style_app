import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class APIError {
  final String message;
  final String? details;
  final APIErrorType type;

  const APIError({
    required this.message,
    this.details,
    required this.type,
  });
}

enum APIErrorType {
  networkError,
  billingError,
  rateLimitError,
  invalidImageError,
  serverError,
  unknownError,
}

class ErrorHandler {
  static APIError handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const APIError(
          message: 'Connection timeout. Please check your internet connection.',
          type: APIErrorType.networkError,
        );

      case DioExceptionType.connectionError:
        return const APIError(
          message:
              'Unable to connect to the service. Please check your internet connection.',
          type: APIErrorType.networkError,
        );

      case DioExceptionType.badResponse:
        return _handleHTTPError(error);

      case DioExceptionType.cancel:
        return const APIError(
          message: 'Request was cancelled.',
          type: APIErrorType.unknownError,
        );

      default:
        return APIError(
          message: 'An unexpected error occurred: ${error.message}',
          type: APIErrorType.unknownError,
        );
    }
  }

  static APIError _handleHTTPError(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    switch (statusCode) {
      case 400:
        if (responseData is Map<String, dynamic>) {
          final errorMessage = responseData['error']?['message'] as String?;
          if (errorMessage != null) {
            if (errorMessage.toLowerCase().contains('billing') ||
                errorMessage.toLowerCase().contains('quota') ||
                errorMessage.toLowerCase().contains('insufficient')) {
              return APIError(
                message:
                    'Hair styling is temporarily unavailable due to billing limits.',
                details:
                    'Please check your OpenAI API billing status or try again later.',
                type: APIErrorType.billingError,
              );
            }
            if (errorMessage.toLowerCase().contains('image') ||
                errorMessage.toLowerCase().contains('format')) {
              return APIError(
                message: 'Invalid image format.',
                details:
                    'Please try with a different image in PNG or JPEG format.',
                type: APIErrorType.invalidImageError,
              );
            }
          }
        }
        return const APIError(
          message: 'Invalid request. Please try with a different image.',
          type: APIErrorType.invalidImageError,
        );

      case 401:
        return const APIError(
          message: 'API authentication failed.',
          details: 'Please check your OpenAI API key configuration.',
          type: APIErrorType.serverError,
        );

      case 429:
        return const APIError(
          message:
              'Too many requests. Please wait a moment before trying again.',
          type: APIErrorType.rateLimitError,
        );

      case 500:
      case 502:
      case 503:
      case 504:
        return const APIError(
          message: 'The hair styling service is temporarily unavailable.',
          details: 'Please try again in a few minutes.',
          type: APIErrorType.serverError,
        );

      default:
        return APIError(
          message: 'Server error (${statusCode ?? 'unknown'})',
          details: responseData?.toString(),
          type: APIErrorType.serverError,
        );
    }
  }

  static APIError handleGenericError(Object error) {
    if (error is DioException) {
      return handleDioError(error);
    }

    final errorMessage = error.toString();

    if (errorMessage.contains('Failed to process image')) {
      return const APIError(
        message: 'Unable to process the selected image.',
        details: 'Please try with a different image.',
        type: APIErrorType.invalidImageError,
      );
    }

    if (errorMessage.contains('Image file not found')) {
      return const APIError(
        message: 'Image file not found.',
        details: 'Please select a new image.',
        type: APIErrorType.invalidImageError,
      );
    }

    return APIError(
      message: 'An unexpected error occurred.',
      details: errorMessage,
      type: APIErrorType.unknownError,
    );
  }

  static void showErrorSnackBar(BuildContext context, APIError error) {
    final colorScheme = Theme.of(context).colorScheme;

    Color backgroundColor;
    IconData icon;

    switch (error.type) {
      case APIErrorType.networkError:
        backgroundColor = Colors.orange;
        icon = Icons.wifi_off;
        break;
      case APIErrorType.billingError:
        backgroundColor = Colors.red;
        icon = Icons.credit_card_off;
        break;
      case APIErrorType.rateLimitError:
        backgroundColor = Colors.blue;
        icon = Icons.hourglass_empty;
        break;
      case APIErrorType.invalidImageError:
        backgroundColor = Colors.purple;
        icon = Icons.image_not_supported;
        break;
      case APIErrorType.serverError:
        backgroundColor = Colors.red.shade700;
        icon = Icons.cloud_off;
        break;
      case APIErrorType.unknownError:
        backgroundColor = colorScheme.error;
        icon = Icons.error;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error.message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (error.details != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      error.details!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: error.type == APIErrorType.billingError
            ? SnackBarAction(
                label: 'Learn More',
                textColor: Colors.white,
                onPressed: () {
                  // TODO: Open help documentation
                },
              )
            : null,
      ),
    );
  }
}
