class NewAlbumEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final int? singerId;
  final bool? isNew;
  final NewAlbumSingerEntity? singer;
  final List<NewAlbumMusicEntity>? musics;

  const NewAlbumEntity({
    this.id,
    this.name,
    this.imageSource,
    this.singerId,
    this.isNew,
    this.singer,
    this.musics,
  });
}

class NewAlbumSingerEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final bool? isBest;

  const NewAlbumSingerEntity({
    this.id,
    this.name,
    this.imageSource,
    this.isBest,
  });
}

class NewAlbumMusicEntity {
  final int? id;
  final String? name;
  final bool? isNew;
  final int? playCount;
  final String? imageSource;
  final String? fileSource;
  final String? minute;
  final String? second;
  final String? singerName;
  final List<NewAlbumCategoryEntity>? categories;
  final int? albumId;
  final NewAlbumMusicAlbumEntity? album;
  final String? creationDate;
  final String? translation;

  const NewAlbumMusicEntity({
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

class NewAlbumCategoryEntity {
  final int? id;
  final String? imageSource;
  final String? title;
  final String? creationDate;

  const NewAlbumCategoryEntity({
    this.id,
    this.imageSource,
    this.title,
    this.creationDate,
  });
}

class NewAlbumMusicAlbumEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final int? singerId;
  final bool? isNew;
  final NewAlbumSingerEntity? singer;

  const NewAlbumMusicAlbumEntity({
    this.id,
    this.name,
    this.imageSource,
    this.singerId,
    this.isNew,
    this.singer,
  });
}
