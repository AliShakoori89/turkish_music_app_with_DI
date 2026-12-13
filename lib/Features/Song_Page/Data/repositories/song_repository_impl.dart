import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Core/Const/base_url.dart';

import '../../../Play_Song_Page/Data/song_model.dart';
import '../../Domain/entities/song_details_entity.dart';
import '../../Domain/entities/song_entity.dart';
import '../../Domain/repositories/song_repository.dart';
import '../mappers/song_mapper.dart';

class SongRepositoryImpl implements SongRepository {
  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  @override
  Future<List<SongEntity>> getAllSongs(String char) async {
    try {
      final response = await _dio.get(
        '/api/Music/GetAll',
        queryParameters: {
          "page": "1",
          "count": "10162",
          "searchChar": char,
        },
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final parsedData = data is String ? jsonDecode(data) : data;

        final List<dynamic> allSongList = parsedData['data'] ?? [];

        return allSongList
            .map((e) => SongDataModel.fromJson(e))
            .map(SongMapper.toEntity)
            .toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<SongDetailsEntity> getSongByID(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      final response = await _dio.get(
        '/api/Music/GetOneMusic/$id',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final parsedData = data is String ? jsonDecode(data) : data;
        final song = parsedData['data'];

        final songModel = SongDataModel.fromJson(song);

        return SongMapper.toDetailsEntity(songModel);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}

