import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/New_Song_Page/Data/dataSources/new_song_remote_data_source.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter({
    this.statusCode = 200,
    this.responseBody = '{"success":true,"data":[]}',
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
  Dio? dio;
  late FakeHttpClientAdapter adapter;
  late NewSongRemoteDataSourceImpl dataSource;

  void createDataSource({
    int statusCode = 200,
    String responseBody = '{"success":true,"data":[]}',
    bool throwNetworkError = false,
  }) {
    dio = Dio(BaseOptions(baseUrl: BaseUrl.baseURL));

    adapter = FakeHttpClientAdapter(
      statusCode: statusCode,
      responseBody: responseBody,
      throwNetworkError: throwNetworkError,
    );

    dio!.httpClientAdapter = adapter;

    dataSource = NewSongRemoteDataSourceImpl(
      dio: dio,
      apiKey: 'test-api-key',
    );
  }

  tearDown(() {
    dio?.close(force: true);
    dio = null;
  });

  group('NewSongRemoteDataSourceImpl', () {
    test('sends GET request with API key and parses songs', () async {
      createDataSource(
        responseBody: '''
        {
          "success": true,
          "message": "OK",
          "lastPage": 1,
          "data": [
            {
              "id": 1,
              "name": "Test Song",
              "isNew": true,
              "playCount": 500,
              "imageSource": "song.jpg",
              "fileSource": "song.mp3",
              "minute": "3",
              "second": "45",
              "singerName": "Test Singer",
              "categories": [
                {
                  "id": 20,
                  "imageSource": "category.jpg",
                  "title": "Pop",
                  "creationDate": "2026-01-01"
                }
              ],
              "albumId": 10,
              "album": {
                "id": 10,
                "name": "Test Album",
                "imageSource": "album.jpg",
                "singerId": 5,
                "isNew": true,
                "singer": {
                  "id": 5,
                  "name": "Test Singer",
                  "imageSource": "singer.jpg",
                  "isBest": true
                }
              },
              "creationDate": "2026-02-01",
              "translation": "Translation"
            }
          ]
        }
        ''',
      );

      final result = await dataSource.getNewSongs();

      expect(result, hasLength(1));

      final song = result.first;

      expect(song.id, 1);
      expect(song.name, 'Test Song');
      expect(song.isNew, true);
      expect(song.playCount, 500);
      expect(song.imageSource, 'song.jpg');
      expect(song.fileSource, 'song.mp3');
      expect(song.minute, '3');
      expect(song.second, '45');
      expect(song.singerName, 'Test Singer');
      expect(song.albumId, 10);
      expect(song.creationDate, '2026-02-01');
      expect(song.translation, 'Translation');

      expect(song.categories, hasLength(1));
      expect(song.categories!.first.title, 'Pop');

      expect(song.album!.name, 'Test Album');
      expect(song.album!.singer!.name, 'Test Singer');
      expect(song.album!.singer!.isBest, true);

      expect(adapter.lastRequest!.method, 'GET');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/Music/GetNewMusics',
      );
      expect(
        adapter.lastRequest!.headers['apikey'],
        'test-api-key',
      );
      expect(
        adapter.lastRequest!.headers['Content-Type'],
        'application/json',
      );
    });

    test('parses JSON string response', () async {
      createDataSource(
        responseBody: '''
        {
          "success": true,
          "data": [
            {"id": 1, "name": "Song One"}
          ]
        }
        ''',
      );

      final result = await dataSource.getNewSongs();

      expect(result, hasLength(1));
      expect(result.first.name, 'Song One');
    });

    test('returns empty list when response data is null', () async {
      createDataSource(
        responseBody: '{"success":true,"data":null}',
      );

      final result = await dataSource.getNewSongs();

      expect(result, isEmpty);
    });

    test('returns empty list when response data is empty', () async {
      createDataSource();

      final result = await dataSource.getNewSongs();

      expect(result, isEmpty);
    });

    test('throws exception when response structure is invalid', () async {
      createDataSource(
        responseBody: '{"success":true,"data":"invalid"}',
      );

      await expectLater(
        dataSource.getNewSongs(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Unexpected error'),
          ),
        ),
      );
    });

    test('wraps DioException when network request fails', () async {
      createDataSource(throwNetworkError: true);

      await expectLater(
        dataSource.getNewSongs(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Dio error'),
          ),
        ),
      );
    });

    test('wraps DioException when server returns non-200 status', () async {
      createDataSource(
        statusCode: 500,
        responseBody: '{"message":"Server error"}',
      );

      await expectLater(
        dataSource.getNewSongs(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Dio error'),
          ),
        ),
      );
    });
  });
}
