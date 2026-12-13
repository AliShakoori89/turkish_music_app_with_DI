import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';

abstract class RecentlyPlaySongEvent {
  List<Object?> get props => [];
}

class GetAllPlayedSongsEvent extends RecentlyPlaySongEvent {}

class SavePlayedSongIDToRecentlyPlayedEvent extends RecentlyPlaySongEvent {
  SavePlayedSongIDToRecentlyPlayedEvent({
    required this.recentlyPlayedSongIdModel,
  });

  final RecentlyPlayedSongEntity recentlyPlayedSongIdModel;

  @override
  List<Object?> get props => [recentlyPlayedSongIdModel];
}
