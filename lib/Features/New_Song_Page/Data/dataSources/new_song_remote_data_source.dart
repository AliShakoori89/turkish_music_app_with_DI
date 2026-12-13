import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ritim/Core/Const/base_url.dart';

import '../models/new_song_model.dart';

abstract class NewSongRemoteDataSource {
  Future<List<NewSongDataModel>> getNewSongs();
}

class NewSongRemoteDataSourceImpl implements NewSongRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;

  NewSongRemoteDataSourceImpl({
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

  @override
  Future<List<NewSongDataModel>> getNewSongs() async {
    try {
      final response = await _dio.get(
        '/api/Music/GetNewMusics',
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

      final data =
          response.data is String ? jsonDecode(response.data) : response.data;

      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid new songs response');
      }

      final newSongModel = NewSongModel.fromJson(data);

      return newSongModel.data ?? [];
    } on DioException catch (error) {
      throw Exception(
        'Dio error: ${error.response?.data ?? error.message}',
      );
    } catch (error) {
      throw Exception('Unexpected error: $error');
    }
  }
}
