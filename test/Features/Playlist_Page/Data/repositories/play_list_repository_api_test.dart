import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Playlist_Page/Data/dataSources/playlist_remote_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/Playlist_Page/Data/repositories/play_list_repository_impl.dart';
import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter({
    required this.statusCode,
    this.responseBody = '{"success":true}',
    this.throwNetworkError = false,
  });

  final int statusCode;
  final String responseBody;
  final bool throwNetworkError;

  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;

    if (throwNetworkError) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }

    return ResponseBody.fromString(
      responseBody,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late FakeHttpClientAdapter adapter;
  late PlayListRepositoryImpl repository;

  void createRepository({
    required int statusCode,
    String responseBody = '{"success":true}',
    bool throwNetworkError = false,
  }) {
    dio = Dio(BaseOptions(baseUrl: BaseUrl.baseURL));

    adapter = FakeHttpClientAdapter(
      statusCode: statusCode,
      responseBody: responseBody,
      throwNetworkError: throwNetworkError,
    );

    dio.httpClientAdapter = adapter;
    repository = PlayListRepositoryImpl(
      dataSource: PlaylistRemoteDataSource(dio: dio),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'accessToken': 'test-access-token',
    });
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('addToPlayList API', () {
    test('should return true when server responds with 200', () async {
      createRepository(statusCode: 200);

      final result = await repository.addToPlayList(10);

      expect(result, isTrue);
      expect(adapter.lastRequest, isNotNull);
      expect(adapter.lastRequest!.method, 'POST');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/PlayList/AddToPlayList',
      );
      expect(
        adapter.lastRequest!.headers['Authorization'],
        'Bearer test-access-token',
      );
    });

    test('should return false when server responds with 500', () async {
      createRepository(statusCode: 500);

      final result = await repository.addToPlayList(10);

      expect(result, isFalse);
    });
  });

  group('removeFromPlayList API', () {
    test('should return true when server responds with 200', () async {
      createRepository(statusCode: 200);

      final result = await repository.removeFromPlayList(10);

      expect(result, isTrue);
      expect(adapter.lastRequest, isNotNull);
      expect(adapter.lastRequest!.method, 'POST');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/PlayList/RemoveFromPlayList',
      );
      expect(
        adapter.lastRequest!.headers['Authorization'],
        'Bearer test-access-token',
      );
    });

    test('should return false when server responds with 500', () async {
      createRepository(statusCode: 500);

      final result = await repository.removeFromPlayList(10);

      expect(result, isFalse);
    });
  });

  group('getMusicFromPlayList API', () {
    test('should return empty list when access token is missing', () async {
      SharedPreferences.setMockInitialValues({});

      createRepository(statusCode: 200);

      final result = await repository.getMusicFromPlayList();

      expect(result, isEmpty);
      expect(adapter.lastRequest, isNull);
    });

    test(
        'should send GET request and return empty list for empty response data',
        () async {
      createRepository(statusCode: 200);

      final result = await repository.getMusicFromPlayList();

      expect(result, isEmpty);
      expect(adapter.lastRequest, isNotNull);
      expect(adapter.lastRequest!.method, 'GET');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/PlayList/GetPlayListOfCurrentUser',
      );
      expect(
        adapter.lastRequest!.headers['Authorization'],
        'Bearer test-access-token',
      );
    });

    test('should return empty list when server responds with 500', () async {
      createRepository(statusCode: 500);

      final result = await repository.getMusicFromPlayList();

      expect(result, isEmpty);
    });

    test('should return empty list when network connection fails', () async {
      createRepository(
        statusCode: 200,
        throwNetworkError: true,
      );

      final result = await repository.getMusicFromPlayList();

      expect(result, isEmpty);
    });

    test('should parse playlist music from successful server response',
        () async {
      createRepository(
        statusCode: 200,
        responseBody: '''
    {
      "success": true,
      "data": {
        "id": 1,
        "userId": 2,
        "musics": [
          {
            "id": 10,
            "name": "Test Song",
            "imageSource": "image.jpg",
            "fileSource": "song.mp3",
            "minute": "3",
            "second": "45",
            "singerName": "Test Singer",
            "albumId": 5,
            "translation": "Test Translation"
          }
        ]
      }
    }
    ''',
      );

      final result = await repository.getMusicFromPlayList();

      expect(result, hasLength(1));
      expect(result.first, isA<PlaylistSongEntity>());
      expect(result.first.id, 10);
      expect(result.first.name, 'Test Song');
      expect(result.first.imageSource, 'image.jpg');
      expect(result.first.fileSource, 'song.mp3');
      expect(result.first.minute, '3');
      expect(result.first.second, '45');
      expect(result.first.singerName, 'Test Singer');
      expect(result.first.albumId, 5);
      expect(result.first.translation, 'Test Translation');
    });
  });
}


