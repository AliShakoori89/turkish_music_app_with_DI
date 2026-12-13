
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Core/Const/base_url.dart';
import 'package:ritim/Features/Authentication_Page/Data/dataSources/user_remote_data_source.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter({
    this.statusCode = 200,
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
  late UserRemoteDataSource dataSource;

  void createDataSource({
    int statusCode = 200,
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

    dataSource = UserRemoteDataSource(
      dio: dio,
      apiKey: 'test-api-key',
    );
  }

  tearDown(() {
    dio.close(force: true);
  });

  group('requestPublic', () {
    test('sends POST request with email and parses success', () async {
      createDataSource(
        responseBody: '{"success":true,"message":"OK"}',
      );

      final result = await dataSource.requestPublic('test@example.com');

      expect(result, 'success');
      expect(adapter.lastRequest!.method, 'POST');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/User/registerPublic',
      );
      expect(
        jsonDecode(adapter.lastRequest!.data as String),
        {'email': 'test@example.com'},
      );
    });

    test('returns server message when registration is unsuccessful',
            () async {
          createDataSource(
            responseBody: '{"success":false,"message":"Already registered"}',
          );

          final result = await dataSource.requestPublic('test@example.com');

          expect(result, 'Already registered');
        });

    test('returns Network error when connection fails', () async {
      createDataSource(throwNetworkError: true);

      final result = await dataSource.requestPublic('test@example.com');

      expect(result, 'Network error');
    });
  });

  group('firstStepLogin', () {
    test('sends POST request with API key and email', () async {
      createDataSource(
        responseBody: '{"success":true}',
      );

      final result = await dataSource.firstStepLogin('test@example.com');

      expect(result, 'success');
      expect(adapter.lastRequest!.method, 'POST');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/User/FirstStepLogin',
      );
      expect(
        adapter.lastRequest!.headers['apikey'],
        'test-api-key',
      );

      final body = jsonDecode(adapter.lastRequest!.data as String);

      expect(body['email'], 'test@example.com');
      expect(body['verificationToken'], 'string');
    });

    test('returns server message when login step fails', () async {
      createDataSource(
        responseBody: '{"success":false,"message":"Invalid email"}',
      );

      final result = await dataSource.firstStepLogin('test@example.com');

      expect(result, 'Invalid email');
    });
  });

  group('userExist', () {
    test('sends registration request and parses response', () async {
      createDataSource(
        responseBody: '{"success":true,"message":"User exists"}',
      );

      final result = await dataSource.userExist('test@example.com');

      expect(result['message'], 'User exists');
      expect(result['statusCode'], true);
      expect(adapter.lastRequest!.method, 'POST');

      final body = jsonDecode(adapter.lastRequest!.data as String);

      expect(body['email'], 'test@example.com');
      expect(body['isAdmin'], false);
    });

    test('returns unsuccessful result when network fails', () async {
      createDataSource(throwNetworkError: true);

      final result = await dataSource.userExist('test@example.com');

      expect(result['statusCode'], false);
    });
  });

  group('secondLogin', () {
    test('sends verification token and parses successful response',
            () async {
          createDataSource(
            responseBody: '''
        {
          "success": true,
          "message": "OK",
          "data": "test-access-token"
        }
        ''',
          );

          final result = await dataSource.secondLogin(
            'test@example.com',
            'verification-token',
          );

          expect(result.success, true);
          expect(result.data, 'test-access-token');
          expect(adapter.lastRequest!.method, 'POST');
          expect(
            adapter.lastRequest!.uri.path,
            '/api/User/SecondStepLogin',
          );
          expect(
            adapter.lastRequest!.headers['apikey'],
            'test-api-key',
          );

          final body = jsonDecode(adapter.lastRequest!.data as String);

          expect(body['email'], 'test@example.com');
          expect(body['verificationToken'], 'verification-token');
        });

    test('returns unsuccessful model when server responds with error',
            () async {
          createDataSource(
            responseBody: '{"success":false,"message":"Invalid token"}',
          );

          final result = await dataSource.secondLogin(
            'test@example.com',
            'invalid-token',
          );

          expect(result.success, false);
          expect(result.message, 'Invalid token');
        });

    test('returns unsuccessful model when network fails', () async {
      createDataSource(throwNetworkError: true);

      final result = await dataSource.secondLogin(
        'test@example.com',
        'verification-token',
      );

      expect(result.success, false);
    });
  });

  group('getCurrentUser', () {
    test('sends GET request with API key and bearer token', () async {
      createDataSource(
        responseBody: '''
        {
          "success": true,
          "data": {
            "id": 1,
            "email": "test@example.com",
            "isAdmin": false,
            "creationDate": "2026-01-01"
          }
        }
        ''',
      );

      final result = await dataSource.getCurrentUser(
        'test-access-token',
      );

      expect(result.data?.id, 1);
      expect(result.data?.email, 'test@example.com');

      expect(adapter.lastRequest!.method, 'GET');
      expect(
        adapter.lastRequest!.uri.path,
        '/api/User/testAuthorize',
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

    test('rethrows DioException when network fails', () async {
      createDataSource(throwNetworkError: true);

      expect(
            () => dataSource.getCurrentUser('test-access-token'),
        throwsA(isA<DioException>()),
      );
    });
  });
}
