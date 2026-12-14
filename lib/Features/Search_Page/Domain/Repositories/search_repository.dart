
import 'package:ritim/Features/Play_Song_Page/Data/get_all_musics_model.dart';
import 'package:ritim/Features/Search_Page/Data/dataSources/search_remote_data_source.dart';

class SearchRepository {
  final SearchRemoteDataSource _remoteDataSource;

  SearchRepository({
    required SearchRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<GetAllMusicDataModel> getSearchSong(String searchWord) {
    return _remoteDataSource.getSearchSong(searchWord);
  }
}
