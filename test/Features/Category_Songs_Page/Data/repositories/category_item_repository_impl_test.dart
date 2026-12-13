import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/dataSources/category_remote_data_source.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/repositories/category_item_repository_impl.dart';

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
  int? receivedCategoryId;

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
    receivedCategoryId = categoryId;

    if (error != null) {
      throw error!;
    }

    return category;
  }
}

void main() {
  group('CategoryItemRepositoryImpl', () {
    late FakeCategoryRemoteDataSource dataSource;
    late CategoryItemRepositoryImpl repository;

    test('returns category songs from remote data source', () async {
      final category = CategoryDataModel(
        id: 10,
        title: 'Pop',
        musics: [
          CategoryMusicsModel(
            id: 101,
            name: 'Test Song',
            singerName: 'Test Singer',
          ),
        ],
      );

      dataSource = FakeCategoryRemoteDataSource(
        category: category,
      );

      repository = CategoryItemRepositoryImpl(
        remoteDataSource: dataSource,
      );

      final result = await repository.getCategorySongs(10);

      expect(result, same(category));
      expect(result.id, 10);
      expect(result.title, 'Pop');
      expect(result.musics, hasLength(1));
      expect(result.musics!.first.name, 'Test Song');

      expect(dataSource.getCategorySongsCallCount, 1);
      expect(dataSource.receivedCategoryId, 10);
      expect(dataSource.getAllCategoriesCallCount, 0);
    });

    test('propagates remote data source exception', () async {
      final exception = Exception('Failed to load category songs');

      dataSource = FakeCategoryRemoteDataSource(
        error: exception,
      );

      repository = CategoryItemRepositoryImpl(
        remoteDataSource: dataSource,
      );

      await expectLater(
        repository.getCategorySongs(10),
        throwsA(same(exception)),
      );

      expect(dataSource.getCategorySongsCallCount, 1);
      expect(dataSource.receivedCategoryId, 10);
    });
  });
}
