import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_repository.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_all_categories.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_bloc/bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_bloc/event.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_bloc/state.dart';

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
  group('CategoryBloc', () {
    late CategoryBloc bloc;

    tearDown(() async {
      await bloc.close();
    });

    test('has initial state', () {
      bloc = CategoryBloc(
        GetAllCategories(FakeCategoryRepository()),
      );

      expect(bloc.state.status, CategoryStatus.initial);
      expect(bloc.state.allCategory, isEmpty);
    });

    test('emits loading and success when categories are loaded', () async {
      final categories = [
        CategoryDataModel(id: 1, title: 'Pop'),
        CategoryDataModel(id: 2, title: 'Rock'),
      ];

      bloc = CategoryBloc(
        GetAllCategories(
          FakeCategoryRepository(categories: categories),
        ),
      );

      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(GetCategoryEvent());

      final emittedStates = await statesFuture;

      expect(
        emittedStates.map((state) => state.status),
        [
          CategoryStatus.loading,
          CategoryStatus.success,
        ],
      );

      expect(bloc.state.allCategory, same(categories));
    });

    test('emits success with empty list when repository returns no categories',
        () async {
      bloc = CategoryBloc(
        GetAllCategories(FakeCategoryRepository()),
      );

      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(GetCategoryEvent());

      final emittedStates = await statesFuture;

      expect(emittedStates.last.status, CategoryStatus.success);
      expect(emittedStates.last.allCategory, isEmpty);
    });

    test('emits loading and error when repository throws', () async {
      bloc = CategoryBloc(
        GetAllCategories(
          FakeCategoryRepository(error: Exception('Network error')),
        ),
      );

      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(GetCategoryEvent());

      final emittedStates = await statesFuture;

      expect(
        emittedStates.map((state) => state.status),
        [
          CategoryStatus.loading,
          CategoryStatus.error,
        ],
      );
    });
  });
}
