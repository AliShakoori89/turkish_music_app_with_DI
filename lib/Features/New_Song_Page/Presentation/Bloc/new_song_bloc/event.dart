abstract class NewSongEvent {
  List<Object> get props => [];
}

class GetNewSongEvent extends NewSongEvent {}

class GetAllNewSongEvent extends NewSongEvent {}
