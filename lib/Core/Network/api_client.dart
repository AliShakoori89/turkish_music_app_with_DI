import 'package:dio/dio.dart';
import 'package:ritim/Core/Const/base_url.dart';

class ApiClient {
  ApiClient._();

  static Dio createDio() {
    return Dio(
      BaseOptions(
        baseUrl: BaseUrl.baseURL,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }
}