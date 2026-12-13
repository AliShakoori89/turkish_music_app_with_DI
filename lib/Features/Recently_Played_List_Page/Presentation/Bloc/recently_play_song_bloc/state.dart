import 'package:equatable/equatable.dart';
import '../../../Domain/entities/recently_played_song_entity.dart';

enum RecentlyPlaySongStatus { initial, success, error, loading }

extension RecentlyPlaySongStatusX on RecentlyPlaySongStatus {
  bool get isInitial => this == RecentlyPlaySongStatus.initial;
  bool get isSuccess => this == RecentlyPlaySongStatus.success;
  bool get isError => this == RecentlyPlaySongStatus.error;
  bool get isLoading => this == RecentlyPlaySongStatus.loading;
}

class RecentlyPlaySongState extends Equatable {
  const RecentlyPlaySongState({
    required this.status,
    required this.allRecentlySongs,
  });

  static RecentlyPlaySongState initial() => const RecentlyPlaySongState(
        status: RecentlyPlaySongStatus.initial,
        allRecentlySongs: <RecentlyPlayedSongEntity>[],
      );

  final RecentlyPlaySongStatus status;
  final List<RecentlyPlayedSongEntity> allRecentlySongs;

  @override
  List<Object?> get props => [status, allRecentlySongs];

  RecentlyPlaySongState copyWith({
    RecentlyPlaySongStatus? status,
    List<RecentlyPlayedSongEntity>? allRecentlySongs,
  }) {
    return RecentlyPlaySongState(
      status: status ?? this.status,
      allRecentlySongs: allRecentlySongs ?? this.allRecentlySongs,
    );
  }
}
