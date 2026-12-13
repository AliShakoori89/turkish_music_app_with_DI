class PlaylistSongEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final String? fileSource;
  final String? minute;
  final String? second;
  final List<PlaylistCategoryEntity>? categories;
  final String? singerName;
  final int? albumId;
  final PlaylistAlbumEntity? album;
  final String? translation;

  const PlaylistSongEntity({
    this.id,
    this.name,
    this.imageSource,
    this.fileSource,
    this.minute,
    this.second,
    this.categories,
    this.singerName,
    this.albumId,
    this.album,
    this.translation,
  });
}

class PlaylistCategoryEntity {
  final int? id;
  final String? imageSource;
  final String? title;
  final List<String>? musics;
  final String? creationDate;

  const PlaylistCategoryEntity({
    this.id,
    this.imageSource,
    this.title,
    this.musics,
    this.creationDate,
  });
}

class PlaylistAlbumEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final int? singerId;
  final bool? isNew;
  final PlaylistSingerEntity? singer;
  final List<String>? musics;

  const PlaylistAlbumEntity({
    this.id,
    this.name,
    this.imageSource,
    this.singerId,
    this.isNew,
    this.singer,
    this.musics,
  });
}

class PlaylistSingerEntity {
  final int? id;
  final String? name;
  final String? imageSource;
  final bool? isBest;

  const PlaylistSingerEntity({
    this.id,
    this.name,
    this.imageSource,
    this.isBest,
  });
}
