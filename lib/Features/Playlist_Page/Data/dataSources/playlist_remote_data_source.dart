import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/Playlist_Page/Data/playlist_song_model.dart';

class PlaylistRemoteDataSource {
  final Dio _dio;

  List<String> playlistIDs = [];

  PlaylistRemoteDataSource({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: BaseUrl.baseURL,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  Future<bool> addToPlayList(int musicID) async {
    try {
      await dotenv.load();
      final String? apiKey = dotenv.env['MAP_APIKEY'];

      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      final body = {
        'musicId': musicID,
        'apiKey': apiKey,
      };

      final response = await _dio.post(
        '/api/PlayList/AddToPlayList',
        data: jsonEncode(body),
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
            'apikey': apiKey,
          },
        ),
      );

      return response.statusCode == 200;
    } on DioException {
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeFromPlayList(int musicID) async {
    try {
      await dotenv.load();
      final String? apiKey = dotenv.env['MAP_APIKEY'];

      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('API key not found in .env file');
      }

      final body = {
        'musicId': musicID,
        'apiKey': apiKey,
      };

      final response = await _dio.post(
        '/api/PlayList/RemoveFromPlayList',
        data: jsonEncode(body),
        options: Options(
          headers: {
            'apikey': apiKey,
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
          },
        ),
      );

      return response.statusCode == 200;
    } on DioException {
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<List<PlaylistMusicModel>> getMusicFromPlayList() async {
    try {
      await dotenv.load();
      final String? apiKey = dotenv.env['MAP_APIKEY'];

      final accessToken = await getAccessTokenValue();

      if (accessToken!.isEmpty) {
        throw Exception('Access token not found');
      }

      final response = await _dio.get(
        '/api/PlayList/GetPlayListOfCurrentUser',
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

        final playlistData = PlaylistModel.fromJson(data);

        if (playlistData.data != null && playlistData.data!.musics != null) {
          return playlistData.data!.musics!;
        }
      }

      return [];
    } on DioException {
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<String?> getAccessTokenValue() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('accessToken');
  }

  Future<void> addMusicIDToList(int id) async {
    final prefs = await SharedPreferences.getInstance();
    playlistIDs = prefs.getStringList('playlistIDs') ?? [];
    playlistIDs.add(id.toString());
    await prefs.setStringList('playlistIDs', playlistIDs);
  }

  Future<void> removeMusicIDFromList(int id) async {
    final prefs = await SharedPreferences.getInstance();
    playlistIDs = prefs.getStringList('playlistIDs') ?? [];
    playlistIDs.remove(id.toString());
    await prefs.setStringList('playlistIDs', playlistIDs);
  }

  Future<bool> isMusicInPlaylist(int id) async {
    final prefs = await SharedPreferences.getInstance();
    playlistIDs = prefs.getStringList('playlistIDs') ?? [];
    return playlistIDs.contains(id.toString());
  }
}
