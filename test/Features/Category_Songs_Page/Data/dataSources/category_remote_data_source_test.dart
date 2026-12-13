import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/dataSources/category_remote_data_source.dart';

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
  late Dio dio;
  late FakeHttpClientAdapter adapter;
  late CategoryRemoteDataSource dataSource;

  void createDataSource({
    int statusCode = 200,
    String responseBody = '{"success":true,"data":[]}',
    bool throwNetworkError = false,
    String? accessToken = 'test-access-token',
  }) {
    dio = Dio(BaseOptions(baseUrl: BaseUrl.baseURL));

    adapter = FakeHttpClientAdapter(
      statusCode: statusCode,
      responseBody: responseBody,
      throwNetworkError: throwNetworkError,
    );

    dio.httpClientAdapter = adapter;

    dataSource = CategoryRemoteDataSource(
      dio: dio,
      apiKey: 'test-api-key',
      getAccessToken: () async => accessToken,
    );
  }

  tearDown(() {
    dio.close(force: true);
  });

  group('getAllCategories', () {
    test('sends GET request with API key and bearer token', () async {
      createDataSource(
        responseBody: '''
        {
          "success": true,
          "message": "OK",
          "lastPage": 1,
          "data": [
            {
              "id": 1,
              "title": "Pop",
              "imageSource": "pop.jpg",
              "musics": []
            }
          ]
        }
        ''',
      );

      final result = await dataSource.getAllCategories();

      expect(result, hasLength(1));
      expect(result.first.id, 1);
      expect(result.first.title, 'Pop');

      expect(adapter.lastRequest!.method, 'GET');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/Category/GetAll',
      );
      expect(
        adapter.lastRequest!.headers['apikey'],
        'test-api-key',
      );
      expect(
        adapter.lastRequest!.headers['Authorization'],
        'Bearer test-access-token',
      );
    });

    test('returns empty list when response data is null', () async {
      createDataSource(
        responseBody: '{"success":true,"data":null}',
      );

      final result = await dataSource.getAllCategories();

      expect(result, isEmpty);
    });

    test('throws exception when access token is null', () async {
      createDataSource(accessToken: null);

      expect(
        () => dataSource.getAllCategories(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Access token not found'),
          ),
        ),
      );

      expect(adapter.lastRequest, isNull);
    });

    test('throws exception when access token is empty', () async {
      createDataSource(accessToken: '');

      expect(
        () => dataSource.getAllCategories(),
        throwsA(isA<Exception>()),
      );

      expect(adapter.lastRequest, isNull);
    });

    test('throws exception when server returns non-200 status', () async {
      createDataSource(
        statusCode: 500,
        responseBody: '{"message":"Server error"}',
      );

      await expectLater(
        dataSource.getAllCategories(),
        throwsA(isA<DioException>()),
      );
    });

    test('rethrows DioException when network fails', () async {
      createDataSource(throwNetworkError: true);

      expect(
        () => dataSource.getAllCategories(),
        throwsA(isA<DioException>()),
      );
    });

    test('throws FormatException when response structure is invalid', () async {
      createDataSource(
        responseBody: '{"success":true,"data":"invalid"}',
      );

      expect(
        () => dataSource.getAllCategories(),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws DioException when response JSON is invalid', () async {
      createDataSource(responseBody: 'invalid-json');

      expect(
        () => dataSource.getAllCategories(),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('getCategorySongs', () {
    test(
      'sends GET request with category ID and parses category songs',
      () async {
        createDataSource(
          responseBody: '''
          {
            "success": true,
            "data": {
              "id": 10,
              "title": "Pop",
              "imageSource": "pop.jpg",
              "musics": [
                {
                  "id": 101,
                  "name": "Test Song",
                  "singerName": "Test Singer",
                  "minute": "3",
                  "second": "30"
                }
              ]
            }
          }
          ''',
        );

        final result = await dataSource.getCategorySongs(10);

        expect(result.id, 10);
        expect(result.title, 'Pop');
        expect(result.musics, hasLength(1));
        expect(result.musics!.first.name, 'Test Song');

        expect(adapter.lastRequest!.method, 'GET');
        expect(
          adapter.lastRequest!.uri.path,
          '/api/Category/GetOneCategory/10',
        );
        expect(
          adapter.lastRequest!.headers['apikey'],
          'test-api-key',
        );
        expect(
          adapter.lastRequest!.headers['Authorization'],
          'Bearer test-access-token',
        );
      },
    );

    test('throws exception when access token is missing', () async {
      createDataSource(accessToken: null);

      expect(
        () => dataSource.getCategorySongs(10),
        throwsA(isA<Exception>()),
      );

      expect(adapter.lastRequest, isNull);
    });

    test('throws exception when server returns non-200 status', () async {
      createDataSource(
        statusCode: 500,
        responseBody: '{"message":"Server error"}',
      );

      await expectLater(
        dataSource.getCategorySongs(10),
        throwsA(isA<DioException>()),
      );
    });

    test('rethrows DioException when network fails', () async {
      createDataSource(throwNetworkError: true);

      expect(
        () => dataSource.getCategorySongs(10),
        throwsA(isA<DioException>()),
      );
    });

    test('throws FormatException when data field is missing', () async {
      createDataSource(
        responseBody: '{"success":true,"message":"Invalid response"}',
      );

      expect(
        () => dataSource.getCategorySongs(10),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException when data field is not a map', () async {
      createDataSource(
        responseBody: '{"success":true,"data":[]}',
      );

      expect(
        () => dataSource.getCategorySongs(10),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws DioException when response JSON is invalid', () async {
      createDataSource(responseBody: 'invalid-json');

      expect(
        () => dataSource.getCategorySongs(10),
        throwsA(isA<DioException>()),
      );
    });
  });
}
