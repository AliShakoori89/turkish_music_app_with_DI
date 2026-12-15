
class MiniPlayerSongModel {
  int? id;
  String? name;
  String? imageSource;
  String? fileSource;
  String? minute;
  String? second;
  String? singerName;
  List<MiniPlayerCategoryModel>? categories;
  int? albumId;
  String? album;
  String? translation;

  MiniPlayerSongModel({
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

  factory MiniPlayerSongModel.fromJson(Map<String, dynamic> json) {
    return MiniPlayerSongModel(
      id: json['id'],
      name: json['name'],
      imageSource: json['imageSource'],
      fileSource: json['fileSource'],
      minute: json['minute'],
      second: json['second'],
      singerName: json['singerName'],
      categories: json['categories'] != null
          ? (json['categories'] as List)
          .map((e) => MiniPlayerCategoryModel.fromJson(e))
          .toList()
          : null,
      albumId: json['albumId'],
      album: json['album'],
      translation: json['translation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imageSource': imageSource,
      'fileSource': fileSource,
      'minute': minute,
      'second': second,
      'singerName': singerName,
      'categories': categories?.map((e) => e.toJson()).toList(),
      'albumId': albumId,
      'album': album,
      'translation': translation,
    };
  }
}

class MiniPlayerCategoryModel {
  int? id;
  String? imageSource;
  String? title;
  List<String>? musics;
  String? creationDate;

  MiniPlayerCategoryModel({
    this.id,
    this.imageSource,
    this.title,
    this.musics,
    this.creationDate,
  });

  factory MiniPlayerCategoryModel.fromJson(Map<String, dynamic> json) {
    return MiniPlayerCategoryModel(
      id: json['id'],
      imageSource: json['imageSource'],
      title: json['title'],
      musics: (json['musics'] as List?)?.cast<String>(),
      creationDate: json['creationDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageSource': imageSource,
      'title': title,
      'musics': musics,
      'creationDate': creationDate,
    };
  }
}
