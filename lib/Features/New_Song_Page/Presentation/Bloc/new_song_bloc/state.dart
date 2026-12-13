import 'package:equatable/equatable.dart';

import 'package:ritim/Features/New_Song_Page/Domain/entities/new_song_entity.dart';

enum NewSongStatus { initial, success, error, loading }

extension NewSongStatusX on NewSongStatus {
  bool get isInitial => this == NewSongStatus.initial;
  bool get isSuccess => this == NewSongStatus.success;
  bool get isError => this == NewSongStatus.error;
  bool get isLoading => this == NewSongStatus.loading;
}

class NewSongState extends Equatable {
  const NewSongState({
    required this.status,
    required this.newSong,
    required this.allNewSong,
  });

  static NewSongState initial() => const NewSongState(
        status: NewSongStatus.initial,
        newSong: <NewSongEntity>[],
        allNewSong: <NewSongEntity>[],
      );

  final NewSongStatus status;
  final List<NewSongEntity> newSong;
  final List<NewSongEntity> allNewSong;

  @override
  List<Object?> get props => [status, newSong, allNewSong];

  NewSongState copyWith({
    NewSongStatus? status,
    List<NewSongEntity>? newMusic,
    List<NewSongEntity>? allNewSong,
  }) {
    return NewSongState(
      status: status ?? this.status,
      newSong: newMusic ?? newSong,
      allNewSong: allNewSong ?? this.allNewSong,
    );
  }
}
