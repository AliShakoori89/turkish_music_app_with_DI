import 'package:equatable/equatable.dart';

class RecentlyPlayedSongEntity extends Equatable {
  const RecentlyPlayedSongEntity({
    this.id,
    this.name,
    this.singerName,
    this.imageSource,
    this.fileSource,
    this.minute,
    this.second,
    this.albumId,
    this.albumName,
    this.translation,
  });

  final int? id;
  final String? name;
  final String? singerName;
  final String? imageSource;
  final String? fileSource;
  final String? minute;
  final String? second;
  final int? albumId;
  final String? albumName;
  final String? translation;

  @override
  List<Object?> get props => [
        id,
        name,
        singerName,
        imageSource,
        fileSource,
        minute,
        second,
        albumId,
        albumName,
        translation,
      ];
}
