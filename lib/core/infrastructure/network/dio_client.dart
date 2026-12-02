import 'package:dio/dio.dart';

class DioClient {
  DioClient({
    required String baseUrl,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    int retryCount = 0,
    Duration retryDelay = const Duration(seconds: 1),
  }) : _dio = _buildDio(
          baseUrl,
          connectTimeout ?? defaultTimeout,
          receiveTimeout ?? defaultTimeout,
          sendTimeout ?? defaultTimeout,
          retryCount,
          retryDelay,
        );

  static const Duration defaultTimeout = Duration(seconds: 15);

  final Dio _dio;

  Dio get dio => _dio;

  static Dio _buildDio(
    String baseUrl,
    Duration connectTimeout,
    Duration receiveTimeout,
    Duration sendTimeout,
    int retryCount,
    Duration retryDelay,
  ) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        responseType: ResponseType.json,
      ),
    );

    if (retryCount > 0) {
      dio.interceptors.add(
        _RetryInterceptor(
          dio: dio,
          retries: retryCount,
          delay: retryDelay,
        ),
      );
    }

    dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );

    return dio;
  }
}

class _RetryInterceptor extends Interceptor {
  _RetryInterceptor({
    required this.dio,
    required this.retries,
    required this.delay,
  });

  final Dio dio;
  final int retries;
  final Duration delay;

  static const String _retriesKey = 'dio_client_retries';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (!_isRetryable(err)) {
      handler.next(err);
      return;
    }

    final attempt = (err.requestOptions.extra[_retriesKey] as int?) ?? 0;
    if (attempt >= retries) {
      handler.next(err);
      return;
    }

    err.requestOptions.extra[_retriesKey] = attempt + 1;
    await Future<void>.delayed(delay);

    try {
      final response = await dio.fetch(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  bool _isRetryable(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.connectionError:
        return true;
      default:
        return false;
    }
  }
}
