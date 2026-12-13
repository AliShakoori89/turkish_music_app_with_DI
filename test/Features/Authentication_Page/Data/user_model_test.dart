import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Authentication_Page/Data/models/user_model.dart';
import 'package:ritim/Features/Authentication_Page/Domain/entities/user.dart';

void main() {
  group('UserModel', () {
    const user = User(
      id: 10,
      email: 'test@example.com',
      isAdmin: true,
      creationDate: '2026-12-06',
    );

    test('should convert Entity to Model', () {
      final model = UserModel.fromEntity(user);

      expect(model.data?.id, 10);
      expect(model.data?.email, 'test@example.com');
      expect(model.data?.isAdmin, true);
      expect(model.data?.creationDate, '2026-12-06');
      expect(model.success, true);
    });

    test('should convert Model to Entity', () {
      final model = UserModel(
        data: Data(
          id: 10,
          email: 'test@example.com',
          isAdmin: true,
          creationDate: '2026-12-06',
        ),
      );

      final entity = model.toEntity();

      expect(entity.id, 10);
      expect(entity.email, 'test@example.com');
      expect(entity.isAdmin, true);
      expect(entity.creationDate, '2026-12-06');
    });

    test('should parse JSON into Model', () {
      final model = UserModel.fromJson({
        'data': {
          'id': 10,
          'email': 'test@example.com',
          'isAdmin': true,
          'creationDate': '2026-12-06',
        },
        'success': true,
        'message': 'Success',
        'lastPage': 1,
      });

      expect(model.data?.id, 10);
      expect(model.data?.email, 'test@example.com');
      expect(model.success, true);
      expect(model.message, 'Success');
      expect(model.lastPage, 1);
    });

    test('should handle JSON without data', () {
      final model = UserModel.fromJson({
        'success': false,
        'message': 'User not found',
      });

      expect(model.data, isNull);
      expect(model.success, false);
      expect(model.message, 'User not found');
    });

    test('should convert Model to JSON', () {
      final model = UserModel(
        data: Data(
          id: 10,
          email: 'test@example.com',
          isAdmin: true,
          creationDate: '2026-12-06',
        ),
        success: true,
        message: 'Success',
        lastPage: 1,
      );

      final json = model.toJson();

      expect(json['data']['id'], 10);
      expect(json['data']['email'], 'test@example.com');
      expect(json['success'], true);
      expect(json['message'], 'Success');
      expect(json['lastPage'], 1);
    });
  });
}