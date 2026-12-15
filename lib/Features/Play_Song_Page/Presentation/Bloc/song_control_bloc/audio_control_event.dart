part of 'audio_control_bloc.dart';


@immutable
class AudioControlEvent {}

class PlaySongEvent extends AudioControlEvent {
  final SongDataModel currentSong;
  final List<MiniPlayerSongEntity> currentAlbum;
  PlaySongEvent({required this.currentSong, required this.currentAlbum});
}

class PlayNextSongEvent extends AudioControlEvent {
  final List<MiniPlayerSongEntity> currentAlbum;
  final String singerName;
  final PlaylistBloc playlistBloc;
  final PlayButtonStateBloc playButtonStateBloc;

  PlayNextSongEvent(
      {required this.currentAlbum,
      required this.singerName,
      required this.playlistBloc,
      required this.playButtonStateBloc});
}

class PlayNextLocalSongEvent extends AudioControlEvent {
  final List<FileSystemEntity> currentAlbum;

  PlayNextLocalSongEvent({required this.currentAlbum});
}

class PlayPreviousSongEvent extends AudioControlEvent {
  final List<MiniPlayerSongEntity> currentAlbum;
  final String singerName;
  final PlaylistBloc playlistBloc;
  final PlayButtonStateBloc playButtonStateBloc;

  PlayPreviousSongEvent(
      {required this.currentAlbum,
      required this.singerName,
      required this.playlistBloc,
      required this.playButtonStateBloc});
}

class PlayPreviousLocalSongEvent extends AudioControlEvent {
  final List<FileSystemEntity> localSongs;

  PlayPreviousLocalSongEvent({required this.localSongs});
}

class PauseSongEvent extends AudioControlEvent {}

class PlaySelectedSongEvent extends AudioControlEvent {
  final SongDataModel currentSong;
  final List<MiniPlayerSongEntity> currentAlbum;
  final PlaylistBloc playlistBloc;
  final PlayButtonStateBloc playButtonStateBloc;

  PlaySelectedSongEvent(
      {required this.currentSong,
      required this.currentAlbum,
      required this.playlistBloc,
      required this.playButtonStateBloc});
}

class InitialSongEvent extends AudioControlEvent {}

class ResumeSongEvent extends AudioControlEvent {}

class StopRepeatingEvent extends AudioControlEvent {}

class RepeatSongEvent extends AudioControlEvent {}

class SongCompletedEvent extends AudioControlEvent {}

class AudioPlayDisposeEvent extends AudioControlEvent {}

class AudioPositionChangedEvent extends AudioControlEvent {
  final Duration position;
  AudioPositionChangedEvent({required this.position});
}
