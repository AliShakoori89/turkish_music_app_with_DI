
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/album_model.dart';

abstract class AlbumRemoteDataSource {
  Future<List<AlbumDataModel>> getAllAlbum(String char);

  Future<AlbumModel> getSingerAllAlbum(int singerID);

  Future<AlbumDataModel> getAlbumByID(int albumID);
}

class AlbumRemoteDataSourceImpl implements AlbumRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;
  final Future<SharedPreferences> Function() _preferencesProvider;

  AlbumRemoteDataSourceImpl({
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
  Future<List<AlbumDataModel>> getAllAlbum(String char) async {
    try {
      final response = await _dio.get(
        '/api/Album/GetAll',
        queryParameters: {
          'page': '1',
          'count': '4000',
          'searchChar': char,
        },
        options: _headers(),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final data = _decodeResponse(response.data);
      final List<dynamic> albums = data['data'] ?? [];

      return albums
          .map((item) => AlbumDataModel.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<AlbumModel> getSingerAllAlbum(int singerID) async {
    try {
      final accessToken = await _getAccessToken();

      final response = await _dio.get(
        '/api/Album/GetAlbumsBySingerId/$singerID',
        options: _headers(accessToken: accessToken),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      return AlbumModel.fromJson(_decodeResponse(response.data));
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<AlbumDataModel> getAlbumByID(int albumID) async {
    try {
      final accessToken = await _getAccessToken();

      final response = await _dio.get(
        '/api/Album/GetOneAlbum/$albumID',
        options: _headers(accessToken: accessToken),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final data = _decodeResponse(response.data);

      return AlbumDataModel.fromJson(data['data']);
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
