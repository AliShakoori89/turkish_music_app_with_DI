
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../Play_Song_Page/Data/song_model.dart';

abstract class SongRemoteDataSource {
  Future<List<SongDataModel>> getAllSongs(String char);

  Future<SongDataModel> getSongByID(int id);
}

class SongRemoteDataSourceImpl implements SongRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;
  final Future<SharedPreferences> Function() _preferencesProvider;

  SongRemoteDataSourceImpl({
    required Dio dio,
    String? apiKey,
    Future<SharedPreferences> Function()? preferencesProvider,
  })  : _dio = dio,
        _apiKey = apiKey ?? dotenv.env['MAP_APIKEY'],
        _preferencesProvider =
            preferencesProvider ?? SharedPreferences.getInstance;

  Future<String> _getAccessToken() async {
    final prefs = await _preferencesProvider();
    final accessToken = prefs.getString('accessToken');

    if (accessToken == null) {
      throw Exception('Access token not found.');
    }

    return accessToken;
  }

  dynamic _decodeResponse(dynamic responseData) {
    return responseData is String
        ? jsonDecode(responseData)
        : responseData;
  }

  Options _headers({String? accessToken}) {
    return Options(
      headers: {
        if (accessToken != null)
          'Authorization': 'Bearer $accessToken',
        'apikey': _apiKey,
        'Content-Type': 'application/json',
      },
    );
  }

  @override
  Future<List<SongDataModel>> getAllSongs(String char) async {
    try {
      final response = await _dio.get(
        '/api/Music/GetAll',
        queryParameters: {
          'page': '1',
          'count': '10162',
          'searchChar': char,
        },
        options: _headers(),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final data = _decodeResponse(response.data);
      final List<dynamic> songs = data['data'] ?? [];

      return songs
          .map((item) => SongDataModel.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<SongDataModel> getSongByID(int id) async {
    try {
      final accessToken = await _getAccessToken();

      final response = await _dio.get(
        '/api/Music/GetOneMusic/$id',
        options: _headers(accessToken: accessToken),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final data = _decodeResponse(response.data);

      return SongDataModel.fromJson(data['data']);
    } on DioException catch (e) {
      throw Exception(
        'Dio error: ${e.response?.data ?? e.message}',
      );
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
