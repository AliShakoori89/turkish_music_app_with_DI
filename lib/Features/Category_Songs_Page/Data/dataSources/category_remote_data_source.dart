import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';

class CategoryRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;
  final Future<String?> Function() _getAccessToken;

  CategoryRemoteDataSource({
    Dio? dio,
    String? apiKey,
    Future<String?> Function()? getAccessToken,
  })  : _dio = dio ?? _createDio(),
        _apiKey = apiKey ?? dotenv.env['MAP_APIKEY'],
        _getAccessToken = getAccessToken ?? _readAccessToken;

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: BaseUrl.baseURL,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
  }

  static Future<String?> _readAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('accessToken');
  }

  dynamic _parseResponseData(dynamic responseData) {
    return responseData is String ? jsonDecode(responseData) : responseData;
  }

  Future<List<CategoryDataModel>> getAllCategories() async {
    final accessToken = await _getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Access token not found');
    }

    final response = await _dio.get(
      '/api/Category/GetAll',
      options: Options(
        headers: {
          'apikey': _apiKey,
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      ),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load categories. Status code: ${response.statusCode}',
      );
    }

    final data = _parseResponseData(response.data);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid categories response');
    }

    if (data['data'] != null && data['data'] is! List) {
      throw const FormatException('Invalid categories data');
    }

    final categoryModel = CategoryModel.fromJson(data);

    return categoryModel.data ?? [];
  }

  Future<CategoryDataModel> getCategorySongs(int categoryId) async {
    final accessToken = await _getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Access token not found');
    }

    final response = await _dio.get(
      '/api/Category/GetOneCategory/$categoryId',
      options: Options(
        headers: {
          'apikey': _apiKey,
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      ),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load category. Status code: ${response.statusCode}',
      );
    }

    final data = _parseResponseData(response.data);

    if (data is! Map<String, dynamic> ||
        data['data'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid category response');
    }

    return CategoryDataModel.fromJson(
      data['data'] as Map<String, dynamic>,
    );
  }
}
