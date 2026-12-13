import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/Home_Page/Data/dataSources/new_album_remote_data_source.dart';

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
  late NewAlbumRemoteDataSourceImpl dataSource;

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

    dataSource = NewAlbumRemoteDataSourceImpl(
      dio: dio,
      apiKey: 'test-api-key',
    );
  }

  tearDown(() {
    dio?.close(force: true);
    dio = null;
  });

  group('NewAlbumRemoteDataSourceImpl', () {
    test('sends GET request with API key and parses albums', () async {
      createDataSource(
        responseBody: '''
        {
          "success": true,
          "message": "OK",
          "lastPage": 1,
          "data": [
            {
              "id": 1,
              "name": "Test Album",
              "imageSource": "album.jpg",
              "singer": {
                "id": 10,
                "name": "Test Singer"
              },
              "musics": []
            }
          ]
        }
        ''',
      );

      final result = await dataSource.getNewAlbum();

      expect(result, hasLength(1));
      expect(result.first.id, 1);
      expect(result.first.name, 'Test Album');
      expect(result.first.singer!.name, 'Test Singer');

      expect(adapter.lastRequest!.method, 'GET');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/Album/GetNewAlbums',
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

    test('returns only the last four albums when response has more than four',
        () async {
      createDataSource(
        responseBody: '''
        {
          "success": true,
          "data": [
            {"id": 1, "name": "Album One"},
            {"id": 2, "name": "Album Two"},
            {"id": 3, "name": "Album Three"},
            {"id": 4, "name": "Album Four"},
            {"id": 5, "name": "Album Five"},
            {"id": 6, "name": "Album Six"}
          ]
        }
        ''',
      );

      final result = await dataSource.getNewAlbum();

      expect(result, hasLength(4));
      expect(
        result.map((album) => album.id).toList(),
        [3, 4, 5, 6],
      );
    });

    test('returns all albums when response has four or fewer albums',
        () async {
      createDataSource(
        responseBody: '''
        {
          "success": true,
          "data": [
            {"id": 1, "name": "Album One"},
            {"id": 2, "name": "Album Two"},
            {"id": 3, "name": "Album Three"}
          ]
        }
        ''',
      );

      final result = await dataSource.getNewAlbum();

      expect(result, hasLength(3));
      expect(
        result.map((album) => album.id).toList(),
        [1, 2, 3],
      );
    });

    test('returns empty list when response data is null', () async {
      createDataSource(
        responseBody: '{"success":true,"data":null}',
      );

      final result = await dataSource.getNewAlbum();

      expect(result, isEmpty);
    });

    test('throws exception when response structure is invalid', () async {
      createDataSource(
        responseBody: '{"success":true,"data":"invalid"}',
      );

      await expectLater(
        dataSource.getNewAlbum(),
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
        dataSource.getNewAlbum(),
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
        dataSource.getNewAlbum(),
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
