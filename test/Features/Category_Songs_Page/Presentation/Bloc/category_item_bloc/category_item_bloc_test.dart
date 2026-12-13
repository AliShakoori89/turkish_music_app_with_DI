import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_category_songs.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/event.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/state.dart';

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
  group('CategoryItemBloc', () {
    late CategoryItemBloc bloc;

    tearDown(() async {
      await bloc.close();
    });

    test('has initial state', () {
      bloc = CategoryItemBloc(
        GetCategorySongs(FakeCategoryItemRepository()),
      );

      expect(bloc.state.status, CategoryItemStatus.initial);
      expect(bloc.state.allCategory, isEmpty);
    });

    test('emits loading and success when category songs are loaded', () async {
      final category = CategoryDataModel(
        id: 10,
        title: 'Pop',
      );

      final repository = FakeCategoryItemRepository(
        category: category,
      );

      bloc = CategoryItemBloc(GetCategorySongs(repository));

      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(GetCategorySongsByIDEvent(categoryID: 10));

      final emittedStates = await statesFuture;

      expect(
        emittedStates.map((state) => state.status),
        [
          CategoryItemStatus.loading,
          CategoryItemStatus.success,
        ],
      );

      expect(bloc.state.category, same(category));
      expect(repository.receivedCategoryId, 10);
    });

    test('emits loading and error when repository throws', () async {
      bloc = CategoryItemBloc(
        GetCategorySongs(
          FakeCategoryItemRepository(
            error: Exception('Network error'),
          ),
        ),
      );

      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(GetCategorySongsByIDEvent(categoryID: 10));

      final emittedStates = await statesFuture;

      expect(
        emittedStates.map((state) => state.status),
        [
          CategoryItemStatus.loading,
          CategoryItemStatus.error,
        ],
      );
    });

    test('resets state to initial', () async {
      bloc = CategoryItemBloc(
        GetCategorySongs(
          FakeCategoryItemRepository(
            category: CategoryDataModel(id: 10, title: 'Pop'),
          ),
        ),
      );

      final loadFuture = bloc.stream
          .firstWhere((state) => state.status == CategoryItemStatus.success);

      bloc.add(GetCategorySongsByIDEvent(categoryID: 10));

      await loadFuture;

      final resetFuture = bloc.stream.firstWhere(
        (state) => state.status == CategoryItemStatus.initial,
      );

      bloc.add(ResetCategorySongsEvent());

      final resetState = await resetFuture;

      expect(resetState.status, CategoryItemStatus.initial);
      expect(resetState.allCategory, isEmpty);
    });
  });
}
