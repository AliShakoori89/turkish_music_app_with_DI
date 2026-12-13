import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../../Core/Const/base_url.dart';
import '../../Domain/entities/singer_entity.dart';
import '../../Domain/repositories/singer_repository.dart';
import '../mappers/singer_mapper.dart';
import '../models/singer_model.dart';

class SingerRepositoryImpl implements SingerRepository {
  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      headers: {
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  @override
  Future<List<SingerEntity>> getFamousSinger() async {
    try {
      await dotenv.load();

      final response = await dio.get(
        '/api/Singer/GetAll',
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final jsonData =
            response.data is String ? jsonDecode(response.data) : response.data;

        final singerModel = SingerModel.fromJson(jsonData);

        return singerModel.data
            .where((singer) => singer.isBest == true)
            .toList()
            .reversed
            .map(SingerMapper.toEntity)
            .toList();
      }

      return [];
    } on DioException {
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<SingerEntity>> getAllSinger() async {
    try {
      await dotenv.load();

      final response = await dio.get(
        '/api/Singer/GetAll',
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final jsonData =
            response.data is String ? jsonDecode(response.data) : response.data;

        final singerModel = SingerModel.fromJson(jsonData);

        return singerModel.data.map(SingerMapper.toEntity).toList();
      }

      return [];
    } on DioException {
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<String>> getAllSingerName() async {
    try {
      await dotenv.load();

      final response = await dio.get(
        '/api/Singer/GetAll',
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final jsonData =
            response.data is String ? jsonDecode(response.data) : response.data;

        final singerModel = SingerModel.fromJson(jsonData);

        return singerModel.data.map((singer) => singer.name ?? '').toList();
      }

      return [];
    } on DioException {
      return [];
    } catch (e) {
      return [];
    }
  }
}
