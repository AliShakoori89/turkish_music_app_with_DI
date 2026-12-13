import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/dataSources/category_remote_data_source.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/repositories/category_repository_impl.dart';

class FakeCategoryRemoteDataSource implements CategoryRemoteDataSource {
  FakeCategoryRemoteDataSource({
    this.categories = const [],
    CategoryDataModel? category,
    this.error,
  }) : category = category ?? CategoryDataModel();

  final List<CategoryDataModel> categories;
  final CategoryDataModel category;
  final Object? error;

  int getAllCategoriesCallCount = 0;
  int getCategorySongsCallCount = 0;

  @override
  Future<List<CategoryDataModel>> getAllCategories() async {
    getAllCategoriesCallCount++;

    if (error != null) {
      throw error!;
    }

    return categories;
  }

  @override
  Future<CategoryDataModel> getCategorySongs(int categoryId) async {
    getCategorySongsCallCount++;

    if (error != null) {
      throw error!;
    }

    return category;
  }
}

void main() {
  group('CategoryRepositoryImpl', () {
    late FakeCategoryRemoteDataSource dataSource;
    late CategoryRepositoryImpl repository;

    test('returns categories from remote data source', () async {
      final categories = [
        CategoryDataModel(
          id: 1,
          title: 'Pop',
          musics: [],
        ),
        CategoryDataModel(
          id: 2,
          title: 'Rock',
          musics: [],
        ),
      ];

      dataSource = FakeCategoryRemoteDataSource(
        categories: categories,
      );

      repository = CategoryRepositoryImpl(
        remoteDataSource: dataSource,
      );

      final result = await repository.getAllCategory();

      expect(result, same(categories));
      expect(result, hasLength(2));
      expect(result.first.id, 1);
      expect(result.first.title, 'Pop');
      expect(dataSource.getAllCategoriesCallCount, 1);
      expect(dataSource.getCategorySongsCallCount, 0);
    });

    test('returns empty list when remote data source returns empty list',
        () async {
      dataSource = FakeCategoryRemoteDataSource();

      repository = CategoryRepositoryImpl(
        remoteDataSource: dataSource,
      );

      final result = await repository.getAllCategory();

      expect(result, isEmpty);
      expect(dataSource.getAllCategoriesCallCount, 1);
    });

    test('propagates remote data source exception', () async {
      final exception = Exception('Failed to load categories');

      dataSource = FakeCategoryRemoteDataSource(
        error: exception,
      );

      repository = CategoryRepositoryImpl(
        remoteDataSource: dataSource,
      );

      await expectLater(
        repository.getAllCategory(),
        throwsA(same(exception)),
      );

      expect(dataSource.getAllCategoriesCallCount, 1);
    });
  });
}
