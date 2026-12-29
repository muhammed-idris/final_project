import 'dart:io';

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../error/exceptions.dart';

/// Configured Dio wrapper with explicit timeouts, base URL, and typed error mapping.
class DioClient {
  DioClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                sendTimeout: ApiConstants.sendTimeout,
                responseType: ResponseType.json,
                headers: const {
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on SocketException {
      throw const NetworkException();
    } catch (_) {
      throw const ServerException(
        message: 'An unexpected network error occurred.',
      );
    }
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        return const NetworkException();

      case DioExceptionType.cancel:
        return const RequestCancelledException();

      case DioExceptionType.badCertificate:
        return const NetworkException(
          'Unable to verify a secure connection to TMDB.',
        );

      case DioExceptionType.badResponse:
        return _mapBadResponse(error.response);

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return const NetworkException();
        }
        return const ServerException(
          message: 'Unable to reach TMDB right now. Please try again.',
        );
    }
  }

  ServerException _mapBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final serverMessage = _extractTmdbStatusMessage(response?.data);

    if (statusCode == 401 || statusCode == 403) {
      return ServerException(
        statusCode: statusCode,
        message: serverMessage ??
            'Invalid TMDB API key. Verify your TMDB_API_KEY value.',
      );
    }
    if (statusCode == 404) {
      return ServerException(
        statusCode: statusCode,
        message: serverMessage ?? 'The requested TMDB endpoint was not found.',
      );
    }
    if (statusCode == 429) {
      return ServerException(
        statusCode: statusCode,
        message: 'Too many requests to TMDB. Please wait a moment and retry.',
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return ServerException(
        statusCode: statusCode,
        message: 'TMDB servers are currently unavailable ($statusCode).',
      );
    }
    return ServerException(
      statusCode: statusCode,
      message: serverMessage ??
          'Request failed${statusCode != null ? ' ($statusCode)' : ''}.',
    );
  }

  String? _extractTmdbStatusMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final raw = data['status_message'];
      if (raw is String && raw.trim().isNotEmpty) {
        return raw.trim();
      }
    }
    return null;
  }
}
