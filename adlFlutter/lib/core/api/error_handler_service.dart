import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../api/models/api_response.dart';
import 'api_config.dart';

/// Centralized error handling service for the entire app
class ErrorHandlerService {
  static final ErrorHandlerService _instance = ErrorHandlerService._internal();
  factory ErrorHandlerService() => _instance;
  ErrorHandlerService._internal();

  static ErrorHandlerService get instance => _instance;

  /// Process any error and return user-friendly message
  String processError(dynamic error) {
    if (error is ApiError) {
      return _getUserFriendlyMessage(error);
    }
    
    if (error is DioException) {
      final apiError = convertDioExceptionToApiError(error);
      return _getUserFriendlyMessage(apiError);
    }
    
    if (error is Exception) {
      return _handleGenericException(error);
    }
    
    return 'Something went wrong. Please try again.';
  }

  /// Convert DioException to ApiError with dynamic message extraction
  ApiError convertDioExceptionToApiError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return ApiError.networkError(ApiConfig.serverNotRespond);
      
      case DioExceptionType.sendTimeout:
        return ApiError.networkError('Send timeout. Your request is taking too long to send. Please check your connection and try again.');
      
      case DioExceptionType.receiveTimeout:
        return ApiError.networkError('Receive timeout. The server response is taking too long. Please try again.');
      
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 500;
        final responseData = e.response?.data;
        final errorMessage = _extractErrorMessageFromResponse(responseData, statusCode);
        
        if (statusCode >= 500) {
          return ApiError.serverError(errorMessage, statusCode);
        } else {
          return ApiError.clientError(errorMessage, statusCode);
        }
      
      case DioExceptionType.cancel:
        return ApiError.networkError('Request was cancelled. Please try again.');
      
      case DioExceptionType.connectionError:
        return ApiError.networkError('No internet connection. Please check your network settings and try again.');
      
      case DioExceptionType.badCertificate:
        return ApiError.networkError('Security certificate error. Please check your connection and try again.');
      
      case DioExceptionType.unknown:
        return ApiError.networkError('Unknown network error: ${e.message ?? 'Please check your connection and try again.'}');
    }
  }

  /// Extract error message from API response with multiple fallback strategies
  String _extractErrorMessageFromResponse(dynamic responseData, int statusCode) {
    // Try to extract message from various possible response formats
    if (responseData is Map<String, dynamic>) {
      // Check for common error message fields
      if (responseData['message'] != null) {
        return responseData['message'].toString();
      }
      if (responseData['error'] != null) {
        if (responseData['error'] is String) {
          return responseData['error'].toString();
        } else if (responseData['error'] is Map<String, dynamic>) {
          final errorMap = responseData['error'] as Map<String, dynamic>;
          if (errorMap['message'] != null) {
            return errorMap['message'].toString();
          }
        }
      }
      if (responseData['errors'] != null) {
        if (responseData['errors'] is List && (responseData['errors'] as List).isNotEmpty) {
          return (responseData['errors'] as List).first.toString();
        }
      }
      if (responseData['detail'] != null) {
        return responseData['detail'].toString();
      }
      if (responseData['msg'] != null) {
        return responseData['msg'].toString();
      }
      if (responseData['error_message'] != null) {
        return responseData['error_message'].toString();
      }
    }
    
    // Fallback messages based on status code
    return _getFallbackMessage(statusCode);
  }

  /// Get fallback message based on HTTP status code
  String _getFallbackMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input and try again.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 403:
        return 'Access forbidden. You don\'t have permission to perform this action.';
      case 404:
        return 'Resource not found. Please check your request.';
      case 422:
        return 'Validation error. Please check your input.';
      case 429:
        return 'Too many requests. Please wait a moment and try again.';
      case 500:
        return 'Internal server error. Please try again later.';
      case 502:
        return 'Bad gateway. The server is temporarily unavailable.';
      case 503:
        return 'Service unavailable. Please try again later.';
      case 504:
        return 'Gateway timeout. The server is taking too long to respond.';
      default:
        return 'Request failed with status code $statusCode. Please try again.';
    }
  }

  /// Get user-friendly message from ApiError
  String _getUserFriendlyMessage(ApiError error) {
    // Use the dynamic message from API if it's user-friendly
    if (error.message.isNotEmpty && _isUserFriendlyMessage(error.message)) {
      return error.message;
    }

    // Provide context-specific fallback messages
    if (error.isNetworkError) {
      if (error.message.contains('timeout')) {
        return 'Request timeout. Please check your connection and try again.';
      } else if (error.message.contains('connection')) {
        return 'No internet connection. Please check your network and try again.';
      } else {
        return 'Network error. Please check your connection and try again.';
      }
    } else if (error.isServerError) {
      return 'Server is temporarily unavailable. Please try again in a few moments.';
    } else if (error.isClientError) {
      switch (error.statusCode) {
        case 400:
          return 'Invalid request. Please check your input and try again.';
        case 401:
          return 'Session expired. Please login again.';
        case 403:
          return 'Access denied. You don\'t have permission to perform this action.';
        case 404:
          return 'Service not found. Please try again later.';
        case 422:
          return 'Validation error. Please check your input.';
        case 429:
          return 'Too many requests. Please wait a moment and try again.';
        default:
          return error.message.isNotEmpty ? error.message : 'Request failed. Please try again.';
      }
    }

    // Default fallback
    return error.message.isNotEmpty ? error.message : 'Something went wrong. Please try again.';
  }

  /// Check if the error message is user-friendly (not technical jargon)
  bool _isUserFriendlyMessage(String message) {
    final technicalTerms = [
      'dioexception',
      'socketexception',
      'handshake',
      'certificate',
      'ssl',
      'tls',
      'http',
      'status code',
      'exception',
      'error code',
    ];
    
    final lowerMessage = message.toLowerCase();
    return !technicalTerms.any((term) => lowerMessage.contains(term));
  }

  /// Handle generic exceptions
  String _handleGenericException(Exception e) {
    final errorString = e.toString().toLowerCase();
    
    if (errorString.contains('timeout')) {
      return 'Request timeout. Please check your connection and try again.';
    } else if (errorString.contains('connection') || errorString.contains('network')) {
      return 'Network error. Please check your connection and try again.';
    } else if (errorString.contains('socket')) {
      return 'Connection lost. Please check your internet and try again.';
    } else if (errorString.contains('handshake')) {
      return 'Security connection error. Please check your connection and try again.';
    }
    
    return 'Something went wrong. Please try again.';
  }

  /// Get error styling information for UI
  ErrorStyle getErrorStyle(String message) {
    final lowerMessage = message.toLowerCase();
    
    // Network/Connection errors - Red background
    if (lowerMessage.contains('network') || 
        lowerMessage.contains('connection') || 
        lowerMessage.contains('timeout') ||
        lowerMessage.contains('internet')) {
      return ErrorStyle(
        backgroundColor: const Color(0xFFE53E3E), // Red
        icon: 'wifi_slash',
        duration: const Duration(seconds: 5),
      );
    }
    
    // Server errors - Orange background
    if (lowerMessage.contains('server') || 
        lowerMessage.contains('unavailable') ||
        lowerMessage.contains('temporarily')) {
      return ErrorStyle(
        backgroundColor: const Color(0xFFED8936), // Orange
        icon: 'exclamationmark_triangle',
        duration: const Duration(seconds: 4),
      );
    }
    
    // Validation/Client errors - Yellow background
    if (lowerMessage.contains('validation') || 
        lowerMessage.contains('invalid') ||
        lowerMessage.contains('check your input') ||
        lowerMessage.contains('bad request')) {
      return ErrorStyle(
        backgroundColor: Colors.red, // Amber
        icon: 'exclamationmark_circle',
        duration: const Duration(seconds: 4),
      );
    }
    
    // Authentication errors - Purple background
    if (lowerMessage.contains('unauthorized') || 
        lowerMessage.contains('session') ||
        lowerMessage.contains('login') ||
        lowerMessage.contains('access denied')) {
      return ErrorStyle(
        backgroundColor: const Color(0xFF805AD5), // Purple
        icon: 'lock_shield',
        duration: const Duration(seconds: 4),
      );
    }
    
    // Rate limiting - Blue background
    if (lowerMessage.contains('too many') || 
        lowerMessage.contains('wait') ||
        lowerMessage.contains('moment')) {
      return ErrorStyle(
        backgroundColor: const Color(0xFF3182CE), // Blue
        icon: 'clock',
        duration: const Duration(seconds: 3),
      );
    }
    
    // Default error - Orange background
    return ErrorStyle(
      backgroundColor: const Color(0xFFED8936), // Orange
      icon: 'exclamationmark_triangle',
      duration: const Duration(seconds: 4),
    );
  }
}

/// Error styling configuration
class ErrorStyle {
  final Color backgroundColor;
  final String icon;
  final Duration duration;

  const ErrorStyle({
    required this.backgroundColor,
    required this.icon,
    required this.duration,
  });
}
