import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';

abstract class AlbumEvent {
  List<Object> get props => [];
}

class GetAllAlbumEvent extends AlbumEvent {
  final String char;

  GetAllAlbumEvent({required this.char});

  @override
  List<Object> get props => [char];
}

class GetSingerAllAlbumEvent extends AlbumEvent {
  final int id;

  GetSingerAllAlbumEvent({required this.id});

  @override
  List<Object> get props => [id];
}

class ResetAlbumStateEvent extends AlbumEvent {}

class GetAlbumLengthEvent extends AlbumEvent {
  final int id;

  GetAlbumLengthEvent({required this.id});
  @override
  List<Object> get props => [id];
}

class GetAlbumAllSongsEvent extends AlbumEvent {
  final int albumId;
  final PlayButtonStateBloc playButtonStateBloc;

  GetAlbumAllSongsEvent(
      {required this.albumId, required this.playButtonStateBloc});
  @override
  List<Object> get props => [albumId];
}

class ClearAlbumSearchEvent extends AlbumEvent {}
