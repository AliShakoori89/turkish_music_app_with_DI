import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ritim/Features/Play_Song_Page/Data/get_all_musics_model.dart';

abstract class SearchRemoteDataSource {
  Future<GetAllMusicDataModel> getSearchSong(String searchWord);
}

class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  final Dio _dio;
  final String? _apiKey;

  SearchRemoteDataSourceImpl({
    required Dio dio,
    String? apiKey,
  })  : _dio = dio,
        _apiKey = apiKey ?? dotenv.env['MAP_APIKEY'];

  @override
  Future<GetAllMusicDataModel> getSearchSong(String searchWord) async {
    try {
      final response = await _dio.get(
        '/api/Music/GetAll',
        queryParameters: {
          'page': '1',
          'count': '111',
          'searchChar': searchWord,
        },
        options: Options(
          headers: {
            'apikey': _apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        return GetAllMusicDataModel.fromJson(data);
      }

      throw Exception('Server error: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
