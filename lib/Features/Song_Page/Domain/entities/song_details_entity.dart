import 'package:equatable/equatable.dart';

class SongDetailsEntity extends Equatable {
  const SongDetailsEntity({
    this.id,
    this.name,
    this.imageSource,
    this.fileSource,
    this.minute,
    this.second,
    this.singerName,
    this.albumId,
  });

  final int? id;
  final String? name;
  final String? imageSource;
  final String? fileSource;
  final String? minute;
  final String? second;
  final String? singerName;
  final int? albumId;

  @override
  List<Object?> get props => [
        id,
        name,
        imageSource,
        fileSource,
        minute,
        second,
        singerName,
        albumId,
      ];
}
