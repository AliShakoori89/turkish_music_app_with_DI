import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_category_songs.dart';

class FakeCategoryItemRepository implements CategoryItemRepository {
  FakeCategoryItemRepository({
    CategoryDataModel? category,
    this.error,
  }) : category = category ?? CategoryDataModel();

  final CategoryDataModel category;
  final Object? error;

  int? receivedCategoryId;

  @override
  Future<CategoryDataModel> getCategorySongs(int categoryID) async {
    receivedCategoryId = categoryID;

    if (error != null) {
      throw error!;
    }

    return category;
  }
}

void main() {
  group('GetCategorySongs', () {
    test('returns category songs from repository', () async {
      final category = CategoryDataModel(
        id: 10,
        title: 'Pop',
      );

      final repository = FakeCategoryItemRepository(
        category: category,
      );

      final useCase = GetCategorySongs(repository);

      final result = await useCase(10);

      expect(result, same(category));
    });

    test('passes category ID to repository', () async {
      final repository = FakeCategoryItemRepository();
      final useCase = GetCategorySongs(repository);

      await useCase(25);

      expect(repository.receivedCategoryId, 25);
    });

    test('propagates repository exception', () async {
      final useCase = GetCategorySongs(
        FakeCategoryItemRepository(
          error: Exception('Network error'),
        ),
      );

      await expectLater(
        useCase(10),
        throwsA(isA<Exception>()),
      );
    });
  });
}
