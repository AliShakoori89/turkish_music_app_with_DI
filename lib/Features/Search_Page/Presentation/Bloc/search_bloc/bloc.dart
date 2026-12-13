import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Search_Page/Presentation/Bloc/search_bloc/state.dart';
import '../../../../Play_Song_Page/Data/get_all_musics_model.dart';
import '../../../Domain/Repositories/search_repository.dart';
import 'event.dart';

class SearchWordBloc extends Bloc<SearchWordEvent, SearchWordState> {
  SearchRepository searchRepository = SearchRepository();

  SearchWordBloc(this.searchRepository) : super(SearchWordState.initial()) {
    on<SearchEspecialWordEvent>(_mapSearchEspecialWordEventToState);
  }

  void _mapSearchEspecialWordEventToState(
      SearchEspecialWordEvent event, Emitter<SearchWordState> emit) async {
    try {
      emit(state.copyWith(status: SearchWordStatus.loading));

      GetAllMusicDataModel especialWord =
          await searchRepository.getSearchSong(event.especialWord);

      emit(
        state.copyWith(
            status: SearchWordStatus.success, especialWord: especialWord),
      );
    } catch (error) {
      emit(state.copyWith(status: SearchWordStatus.error));
    }
  }
}
