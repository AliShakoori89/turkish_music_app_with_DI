import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_repository.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_all_categories.dart';

class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository({
    this.categories = const [],
    this.error,
  });

  final List<CategoryDataModel> categories;
  final Object? error;

  @override
  Future<List<CategoryDataModel>> getAllCategory() async {
    if (error != null) {
      throw error!;
    }

    return categories;
  }
}

void main() {
  group('GetAllCategories', () {
    test('returns categories from repository', () async {
      final categories = [
        CategoryDataModel(id: 1, title: 'Pop'),
        CategoryDataModel(id: 2, title: 'Rock'),
      ];

      final useCase = GetAllCategories(
        FakeCategoryRepository(categories: categories),
      );

      final result = await useCase();

      expect(result, same(categories));
      expect(result.length, 2);
    });

    test('returns empty list when repository has no categories', () async {
      final useCase = GetAllCategories(
        FakeCategoryRepository(),
      );

      final result = await useCase();

      expect(result, isEmpty);
    });

    test('propagates repository exception', () async {
      final useCase = GetAllCategories(
        FakeCategoryRepository(error: Exception('Network error')),
      );

      await expectLater(
        useCase(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
