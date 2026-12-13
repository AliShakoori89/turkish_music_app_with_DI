import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/Authentication_Page/Data/models/register_model.dart';
import 'package:ritim/Features/Authentication_Page/Data/models/user_exist_model.dart';
import 'package:ritim/Features/Authentication_Page/Data/models/user_model.dart';

class UserRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;

  UserRemoteDataSource({
    Dio? dio,
    String? apiKey,
  })  : _dio = dio ?? _createDio(),
        _apiKey = apiKey ?? dotenv.env['MAP_APIKEY'];

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: BaseUrl.baseURL,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }

  dynamic _parseResponseData(dynamic responseData) {
    return responseData is String ? jsonDecode(responseData) : responseData;
  }

  Future<String?> requestPublic(String email) async {
    try {
      final response = await _dio.post(
        '/api/User/registerPublic',
        data: jsonEncode({'email': email}),
      );

      final data = _parseResponseData(response.data);
      final responseModel = RegisterModel.fromJson(data);

      if (response.statusCode == 200) {
        return responseModel.success == true
            ? 'success'
            : responseModel.message;
      }

      return 'Server error: ${response.statusCode}';
    } on DioException {
      return 'Network error';
    } catch (_) {
      return 'Unexpected error';
    }
  }

  Future<String?> firstStepLogin(String email) async {
    try {
      final response = await _dio.post(
        '/api/User/FirstStepLogin',
        data: jsonEncode({
          'email': email,
          'verificationToken': 'string',
        }),
        options: Options(
          headers: {
            'apikey': _apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      final Map<String, dynamic> data = _parseResponseData(response.data);

      return data['success'] == true
          ? 'success'
          : data['message'] ?? 'خطا از سمت سرور بدون پیام مشخص';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'خطای شبکه';
    } catch (e) {
      return 'خطای غیرمنتظره: ${e.toString()}';
    }
  }

  Future<Map<String, dynamic>> userExist(String email) async {
    try {
      final response = await _dio.post(
        '/api/User/registerPublic',
        data: jsonEncode({
          'email': email,
          'isAdmin': false,
        }),
      );

      final data = _parseResponseData(response.data);
      final responseModel = UserExistModel.fromJson(data);

      return {
        'message': responseModel.message ?? 'No message',
        'statusCode': responseModel.success,
      };
    } on DioException catch (e) {
      debugPrint(
        'DioException in userExist: ${e.response?.data ?? e.message}',
      );

      return {
        'message': 'خطای شبکه',
        'statusCode': false,
      };
    } catch (e) {
      debugPrint('General error in userExist: $e');

      return {
        'message': 'خطای نامشخص: ${e.toString()}',
        'statusCode': false,
      };
    }
  }

  Future<RegisterModel> secondLogin(
    String email,
    String verificationToken,
  ) async {
    try {
      final response = await _dio.post(
        '/api/User/SecondStepLogin',
        data: jsonEncode({
          'email': email,
          'verificationToken': verificationToken,
        }),
        options: Options(
          headers: {
            'apikey': _apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = _parseResponseData(response.data);
      return RegisterModel.fromJson(data);
    } on DioException catch (e) {
      debugPrint(
        'DioException in secondLogin: ${e.response?.data ?? e.message}',
      );

      return RegisterModel(
        success: false,
        message: 'خطای شبکه',
      );
    } catch (e, stackTrace) {
      debugPrint('General error in secondLogin: $e');
      debugPrint('StackTrace: $stackTrace');

      return RegisterModel(
        success: false,
        message: 'خطای غیرمنتظره: ${e.toString()}',
      );
    }
  }

  Future<UserModel> getCurrentUser(String accessToken) async {
    try {
      final response = await _dio.get(
        '/api/User/testAuthorize',
        options: Options(
          headers: {
            'apikey': _apiKey,
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = _parseResponseData(response.data);

      debugPrint('getCurrentUser success');

      return UserModel.fromJson(data);
    } on DioException catch (e) {
      debugPrint(
        'DioException in getCurrentUser: ${e.response?.data ?? e.message}',
      );

      rethrow;
    } catch (e) {
      debugPrint('General error in getCurrentUser: $e');
      rethrow;
    }
  }
}
