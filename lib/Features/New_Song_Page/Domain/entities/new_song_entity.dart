class NewSongEntity {
  final int? id;
  final String? name;
  final bool? isNew;
  final int? playCount;
  final String? imageSource;
  final String? fileSource;
  final String? minute;
  final String? second;
  final String? singerName;
  final List<NewSongCategoryEntity>? categories;
  final int? albumId;
  final NewSongAlbumEntity? album;
  final String? creationDate;
  final String? translation;

  const NewSongEntity({
    this.id,
    this.name,
    this.isNew,
    this.playCount,
    this.imageSource,
    this.fileSource,
    this.minute,
    this.second,
    this.singerName,
    this.categories,
    this.albumId,
    this.album,
    this.creationDate,
    this.translation,
  });
}

class NewSongCategoryEntity {
  final int? id;
  final String? imageSource;
  final String? title;
  final String? creationDate;

  const NewSongCategoryEntity({
    this.id,
    this.imageSource,
    this.title,
    this.creationDate,
  });
}

class NewSongAlbumEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final int? singerId;
  final bool? isNew;
  final NewSongSingerEntity? singer;

  const NewSongAlbumEntity({
    this.id,
    this.name,
    this.imageSource,
    this.singerId,
    this.isNew,
    this.singer,
  });
}

class NewSongSingerEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final bool? isBest;

  const NewSongSingerEntity({
    this.id,
    this.name,
    this.imageSource,
    this.isBest,
  });
}
