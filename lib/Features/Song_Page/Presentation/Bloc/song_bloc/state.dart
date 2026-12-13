import 'package:equatable/equatable.dart';

import '../../../Domain/entities/song_details_entity.dart';
import '../../../Domain/entities/song_entity.dart';

enum SongStatus { initial, success, error, loading }

extension SongStatusX on SongStatus {
  bool get isInitial => this == SongStatus.initial;
  bool get isSuccess => this == SongStatus.success;
  bool get isError => this == SongStatus.error;
  bool get isLoading => this == SongStatus.loading;
}

class SongState extends Equatable {
  const SongState({
    required this.status,
    required this.allSongList,
    required this.song,
    required this.callback,
    this.searchStatus = SongStatus.initial,
  });

  static SongState initial() => SongState(
        status: SongStatus.initial,
        searchStatus: SongStatus.initial,
        allSongList: const [],
        song: const SongDetailsEntity(),
        callback: _defaultCallbackFunction,
      );

  final SongStatus status;
  final SongStatus searchStatus;
  final List<SongEntity> allSongList;
  final SongDetailsEntity song;
  final Function callback;

  @override
  List<Object?> get props => [
        status,
        searchStatus,
        allSongList,
        song,
        callback,
      ];

  SongState copyWith({
    SongStatus? status,
    SongStatus? searchStatus,
    List<SongEntity>? allSongList,
    SongDetailsEntity? song,
    Function? callback,
  }) {
    return SongState(
      status: status ?? this.status,
      searchStatus: searchStatus ?? this.searchStatus,
      allSongList: allSongList ?? this.allSongList,
      song: song ?? this.song,
      callback: callback ?? this.callback,
    );
  }

  static void _defaultCallbackFunction() {}
}
