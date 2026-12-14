
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/singer_model.dart';

abstract class SingerRemoteDataSource {
  Future<SingerModel> getAllSingers();
}

class SingerRemoteDataSourceImpl implements SingerRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;

  SingerRemoteDataSourceImpl({
    required Dio dio,
    String? apiKey,
  })  : _dio = dio,
        _apiKey = apiKey ?? dotenv.env['MAP_APIKEY'];

  @override
  Future<SingerModel> getAllSingers() async {
    final response = await _dio.get(
      '/api/Singer/GetAll',
      options: Options(
        headers: {
          'apikey': _apiKey,
          'Content-Type': 'application/json',
        },
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }

    final jsonData = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    return SingerModel.fromJson(jsonData);
  }
}
