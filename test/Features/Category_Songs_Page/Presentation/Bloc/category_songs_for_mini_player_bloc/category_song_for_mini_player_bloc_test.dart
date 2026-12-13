import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_category_songs.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/event.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/state.dart';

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
  group('CategorySongForMiniPlayerBloc', () {
    late CategorySongForMiniPlayerBloc bloc;

    tearDown(() async {
      await bloc.close();
    });

    test('has initial state', () {
      bloc = CategorySongForMiniPlayerBloc(
        GetCategorySongs(FakeCategoryItemRepository()),
      );

      expect(
        bloc.state.status,
        CategorySongForMiniPlayerStatus.initial,
      );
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

      bloc = CategorySongForMiniPlayerBloc(
        GetCategorySongs(repository),
      );

      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(
        GetCategorySongForMiniPlayerEvent(categoryID: 10),
      );

      final emittedStates = await statesFuture;

      expect(
        emittedStates.map((state) => state.status),
        [
          CategorySongForMiniPlayerStatus.loading,
          CategorySongForMiniPlayerStatus.success,
        ],
      );

      expect(bloc.state.category, same(category));
      expect(repository.receivedCategoryId, 10);
    });

    test('emits loading and error when repository throws', () async {
      bloc = CategorySongForMiniPlayerBloc(
        GetCategorySongs(
          FakeCategoryItemRepository(
            error: Exception('Network error'),
          ),
        ),
      );

      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(
        GetCategorySongForMiniPlayerEvent(categoryID: 10),
      );

      final emittedStates = await statesFuture;

      expect(
        emittedStates.map((state) => state.status),
        [
          CategorySongForMiniPlayerStatus.loading,
          CategorySongForMiniPlayerStatus.error,
        ],
      );
    });

    test('resets state to initial', () async {
      bloc = CategorySongForMiniPlayerBloc(
        GetCategorySongs(
          FakeCategoryItemRepository(
            category: CategoryDataModel(id: 10, title: 'Pop'),
          ),
        ),
      );

      final loadFuture = bloc.stream.firstWhere(
        (state) => state.status == CategorySongForMiniPlayerStatus.success,
      );

      bloc.add(
        GetCategorySongForMiniPlayerEvent(categoryID: 10),
      );

      await loadFuture;

      final resetFuture = bloc.stream.firstWhere(
        (state) => state.status == CategorySongForMiniPlayerStatus.initial,
      );

      bloc.add(ResetCategorySongForMiniPlayerEvent());

      final resetState = await resetFuture;

      expect(
        resetState.status,
        CategorySongForMiniPlayerStatus.initial,
      );
      expect(resetState.allCategory, isEmpty);
    });
  });
}
