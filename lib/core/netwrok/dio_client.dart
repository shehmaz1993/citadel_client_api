import 'package:dio/dio.dart';
import 'api_constants.dart';

class DioClient {
  static Dio getInstance() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
      ),
    )..interceptors.add(LogInterceptor(responseBody: true));
  }
}