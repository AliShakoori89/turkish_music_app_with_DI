
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/useCases/get_category_songs.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/state.dart';

import 'event.dart';

class CategorySongForMiniPlayerBloc extends Bloc<
    CategorySongForMiniPlayerEvent, CategorySongForMiniPlayerState> {
  final GetCategorySongs getCategorySongs;

  CategorySongForMiniPlayerBloc(this.getCategorySongs)
      : super(CategorySongForMiniPlayerState.initial()) {
    on<GetCategorySongForMiniPlayerEvent>(
      _mapGetCategorySongForMiniPlayerEventToState,
    );
    on<ResetCategorySongForMiniPlayerEvent>(
      _mapResetCategorySongForMiniPlayerEventToState,
    );
  }

  void _mapResetCategorySongForMiniPlayerEventToState(
      ResetCategorySongForMiniPlayerEvent event,
      Emitter<CategorySongForMiniPlayerState> emit,
      ) {
    emit(CategorySongForMiniPlayerState.initial());
  }

  Future<void> _mapGetCategorySongForMiniPlayerEventToState(
      GetCategorySongForMiniPlayerEvent event,
      Emitter<CategorySongForMiniPlayerState> emit,
      ) async {
    try {
      emit(
        state.copyWith(
          status: CategorySongForMiniPlayerStatus.loading,
        ),
      );

      final categoryData = await getCategorySongs(event.categoryID);

      emit(
        state.copyWith(
          status: CategorySongForMiniPlayerStatus.success,
          category: categoryData,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CategorySongForMiniPlayerStatus.error,
        ),
      );
    }
  }
}
