
class MiniPlayerEntity {
  final int? songID;
  final String? songName;
  final String? songsSingerName;
  final String? songImagePath;
  final String? songFilePath;
  final String? minute;
  final String? second;
  final int? categoryID;
  final int? albumID;
  final List<MiniPlayerSongEntity>? songList;
  final String? translation;

  const MiniPlayerEntity({
    required this.songID,
    required this.songName,
    required this.songsSingerName,
    required this.songImagePath,
    required this.songFilePath,
    required this.minute,
    required this.second,
    required this.categoryID,
    required this.albumID,
    required this.songList,
    required this.translation,
  });
}

class MiniPlayerSongEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final String? fileSource;
  final String? minute;
  final String? second;
  final String? singerName;
  final List<MiniPlayerCategoryEntity>? categories;
  final int? albumId;
  final String? album;
  final String? translation;

  const MiniPlayerSongEntity({
    this.id,
    this.name,
    this.imageSource,
    this.fileSource,
    this.minute,
    this.second,
    this.singerName,
    this.categories,
    this.albumId,
    this.album,
    this.translation,
  });
}

class MiniPlayerCategoryEntity {
  final int? id;
  final String? imageSource;
  final String? title;
  final List<String>? musics;
  final String? creationDate;

  const MiniPlayerCategoryEntity({
    this.id,
    this.imageSource,
    this.title,
    this.musics,
    this.creationDate,
  });
}
