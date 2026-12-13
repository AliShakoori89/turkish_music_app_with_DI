import 'package:equatable/equatable.dart';

class SongEntity extends Equatable {
  const SongEntity({
    this.id,
    this.name,
    this.imageSource,
    this.fileSource,
    this.minute,
    this.second,
    this.singerName,
    this.translation,
  });

  final int? id;
  final String? name;
  final String? imageSource;
  final String? fileSource;
  final String? minute;
  final String? second;
  final String? singerName;
  final String? translation;

  @override
  List<Object?> get props => [
        id,
        name,
        imageSource,
        fileSource,
        minute,
        second,
        singerName,
        translation,
      ];
}
