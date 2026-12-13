
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_category_songs.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/state.dart';

import 'event.dart';

class CategoryItemBloc extends Bloc<CategoryItemEvent, CategoryItemState> {
  final GetCategorySongs getCategorySongs;

  CategoryItemBloc(this.getCategorySongs)
      : super(CategoryItemState.initial()) {
    on<GetCategorySongsByIDEvent>(_mapGetCategorySongsByIDEventToState);
    on<ResetCategorySongsEvent>(_mapResetCategorySongsByIDEventToState);
  }

  void _mapResetCategorySongsByIDEventToState(
      ResetCategorySongsEvent event,
      Emitter<CategoryItemState> emit,
      ) {
    emit(CategoryItemState.initial());
  }

  Future<void> _mapGetCategorySongsByIDEventToState(
      GetCategorySongsByIDEvent event,
      Emitter<CategoryItemState> emit,
      ) async {
    try {
      emit(state.copyWith(status: CategoryItemStatus.loading));

      final categoryData = await getCategorySongs(event.categoryID);

      emit(
        state.copyWith(
          status: CategoryItemStatus.success,
          category: categoryData,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: CategoryItemStatus.error));
    }
  }
}
