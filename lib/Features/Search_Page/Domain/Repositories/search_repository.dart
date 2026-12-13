import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../Core/Const/base_url.dart';
import '../../../Play_Song_Page/Data/get_all_musics_model.dart';

class SearchRepository {
  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL, // آدرس سرور خودت را بگذار
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  FutureOr<GetAllMusicDataModel> getSearchSong(String searchWord) async {
    try {
      final response = await _dio.get('/api/Music/GetAll',
          queryParameters: {
            "page": "1",
            "count": "111",
            "searchChar": searchWord,
          },
          options: Options(
            headers: {
              'apikey': apiKey,
              'Content-Type': 'application/json',
            },
          ));

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;

        final allSongData = GetAllMusicDataModel.fromJson(data);

        return allSongData;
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
