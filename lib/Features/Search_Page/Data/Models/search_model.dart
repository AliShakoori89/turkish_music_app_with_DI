import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Singer_Page/Data/models/album_model.dart';

class SearchItem {
  final AlbumDataModel? album;
  final SongDataModel? song;

  SearchItem({this.album, this.song});
}
