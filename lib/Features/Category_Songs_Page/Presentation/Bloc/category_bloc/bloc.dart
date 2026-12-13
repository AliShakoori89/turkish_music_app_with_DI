
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_all_categories.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_bloc/state.dart';

import 'event.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final GetAllCategories getAllCategories;

  CategoryBloc(this.getAllCategories) : super(CategoryState.initial()) {
    on<GetCategoryEvent>(_mapGetCategoryEventToState);
  }

  Future<void> _mapGetCategoryEventToState(
      GetCategoryEvent event,
      Emitter<CategoryState> emit,
      ) async {
    try {
      emit(state.copyWith(status: CategoryStatus.loading));

      final categoryData = await getAllCategories();

      emit(
        state.copyWith(
          status: CategoryStatus.success,
          allCategory: categoryData,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: CategoryStatus.error));
    }
  }
}
