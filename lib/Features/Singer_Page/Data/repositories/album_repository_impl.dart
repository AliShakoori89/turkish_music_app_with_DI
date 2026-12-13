import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../Core/Const/base_url.dart';
import '../../Domain/repositories/album_repository.dart';
import '../models/album_model.dart';

class AlbumRepositoryImpl implements AlbumRepository {
  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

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
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;

        final List<dynamic> allAlbumList = data['data'] ?? [];

        return allAlbumList
            .map((e) => AlbumDataModel.fromJson(e))
            .toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<List<AlbumDataModel>> getSingerAllAlbum(int singerID) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      final response = await _dio.get(
        '/api/Album/GetAlbumsBySingerId/$singerID',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;

        final singerAllAlbum = AlbumModel.fromJson(data);

        if (singerAllAlbum.data == null || singerAllAlbum.data!.isEmpty) {
          return [];
        }

        final albumNames =
            singerAllAlbum.data!.map((album) => album.name ?? '').toList();

        albumNames.sort((a, b) {
          final yearA = _extractYearOrAlbum(a);
          final yearB = _extractYearOrAlbum(b);

          if (int.tryParse(yearB) != null && int.tryParse(yearA) != null) {
            return int.parse(yearB).compareTo(int.parse(yearA));
          }

          return yearA.compareTo(yearB);
        });

        final List<AlbumDataModel> sortedAlbums = [];

        for (final name in albumNames) {
          for (final album in singerAllAlbum.data!) {
            if (album.name == name) {
              sortedAlbums.add(album);
              break;
            }
          }
        }

        return sortedAlbums;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<List<AlbumDataMusicModel>> getAlbumAllSongsByID(int albumID) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      final response = await _dio.get(
        '/api/Album/GetOneAlbum/$albumID',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;

        final albumData = AlbumDataModel.fromJson(data['data']);

        return albumData.musics ?? [];
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  String _extractYearOrAlbum(String album) {
    final regExp = RegExp(r'\((\d{4})\)');
    final match = regExp.firstMatch(album);

    if (match != null) {
      return match.group(1)!;
    }

    return album;
  }
}
