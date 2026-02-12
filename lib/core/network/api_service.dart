import 'dart:io';
import 'package:dio/dio.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio dio;

  ApiService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://jsonplaceholder.typicode.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: true,
        error: true,
      ),
    );
  }

  Future<Response?> get(
    String path, {
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    int retries = 1,
  }) async {
    try {
      return await dio.get(
        path,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        print('Запрос отменен');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        print('Таймаут');
      } else if (e.type == DioExceptionType.badResponse)
        _handleHttpError(e.response?.statusCode);
      else if (e.type == DioExceptionType.unknown &&
          e.error is SocketException) {
        print('Нет сети');
      } else {
        print('Неизвестная ошибка: ${e.message}');
      }

      if (retries > 0 &&
          (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              (e.type == DioExceptionType.unknown &&
                  e.error is SocketException))) {
        return get(
          path,
          cancelToken: cancelToken,
          onReceiveProgress: onReceiveProgress,
          retries: retries - 1,
        );
      }
      return null;
    }
  }

  void _handleHttpError(int? statusCode) {
    switch (statusCode) {
      case 400:
        print('Неверный запрос (400)');
        break;
      case 401:
        print('Неавторизован (401)');
        break;
      case 500:
        print('Ошибка сервера (500)');
        break;
      default:
        print('Ошибка: $statusCode');
    }
  }
}
