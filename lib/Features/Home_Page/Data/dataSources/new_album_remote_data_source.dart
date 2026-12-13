import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ritim/Core/Const/base_url.dart';

import '../new_album_model.dart';

abstract class NewAlbumRemoteDataSource {
  Future<List<NewAlbumDataModel>> getNewAlbum();
}

class NewAlbumRemoteDataSourceImpl implements NewAlbumRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;

  NewAlbumRemoteDataSourceImpl({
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
  Future<List<NewAlbumDataModel>> getNewAlbum() async {
    try {
      final response = await _dio.get(
        '/api/Album/GetNewAlbums',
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

      final data = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid new albums response');
      }

      final newAlbumModel = NewAlbumModel.fromJson(data);
      final albums = newAlbumModel.data ?? [];

      final startIndex = albums.length > 4 ? albums.length - 4 : 0;

      return albums.sublist(startIndex);
    } on DioException catch (error) {
      throw Exception(
        'Dio error: ${error.response?.data ?? error.message}',
      );
    } catch (error) {
      throw Exception('Unexpected error: $error');
    }
  }
}
