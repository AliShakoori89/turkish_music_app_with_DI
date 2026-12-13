import 'package:equatable/equatable.dart';

class CurrentSongEntity extends Equatable {
  final int songId;
  final int albumId;

  const CurrentSongEntity({
    required this.songId,
    required this.albumId,
  });

  @override
  List<Object?> get props => [songId, albumId];
}