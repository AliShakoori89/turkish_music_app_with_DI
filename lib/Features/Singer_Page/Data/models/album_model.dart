import '../../../Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/New_Song_Page/Domain/entities/new_song_entity.dart';

class AlbumModel {
  List<AlbumDataModel>? data;
  bool? success;
  String? message;
  int? lastPage;

  AlbumModel({this.data, this.success, this.message, this.lastPage});

  AlbumModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <AlbumDataModel>[];
      json['data'].forEach((v) {
        data!.add(AlbumDataModel.fromJson(v));
      });
    }
    success = json['success'];
    message = json['message'];
    lastPage = json['lastPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['success'] = success;
    data['message'] = message;
    data['lastPage'] = lastPage;
    return data;
  }
}

class AlbumDataModel {
  int? id;
  String? name;
  String? imageSource;
  int? singerId;
  bool? isNew;
  AlbumDataSingerModel? singer;
  List<AlbumDataMusicModel>? musics;
  String? translation;

  AlbumDataModel(
      {this.id,
      this.name,
      this.imageSource,
      this.singerId,
      this.isNew,
      this.singer,
      this.musics,
      this.translation});

  AlbumDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    singerId = json['singerId'];
    isNew = json['isNew'];
    singer = json['singer'] != null
        ? AlbumDataSingerModel.fromJson(json['singer'])
        : null;
    if (json['musics'] != null) {
      musics = <AlbumDataMusicModel>[];
      json['musics'].forEach((v) {
        musics!.add(AlbumDataMusicModel.fromJson(v));
      });
    }
    translation = json['translation'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['imageSource'] = imageSource;
    data['singerId'] = singerId;
    data['isNew'] = isNew;
    if (singer != null) {
      data['singer'] = singer!.toJson();
    }
    if (musics != null) {
      data['musics'] = musics!.map((v) => v.toJson()).toList();
    }
    data['translation'] = translation;
    return data;
  }
}

class AlbumDataSingerModel {
  int? id;
  String? name;
  String? imageSource;
  bool? isBest;

  AlbumDataSingerModel({this.id, this.name, this.imageSource, this.isBest});

  AlbumDataSingerModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    isBest = json['isBest'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['imageSource'] = imageSource;
    data['isBest'] = isBest;
    return data;
  }
}

class AlbumDataMusicModel {
  int? id;
  String? name;
  String? imageSource;
  String? fileSource;
  String? minute;
  String? second;
  String? singerName;
  List<AlbumDataCategoriesModel>? categories;
  int? albumId;
  String? album;
  String? translation;

  AlbumDataMusicModel(
      {this.id,
      this.name,
      this.imageSource,
      this.fileSource,
      this.minute,
      this.second,
      this.singerName,
      this.categories,
      this.albumId,
      this.album,
      this.translation});

  AlbumDataMusicModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    fileSource = json['fileSource'];
    minute = json['minute'];
    second = json['second'];
    singerName = json['singerName'];
    if (json['categories'] != null) {
      categories = <AlbumDataCategoriesModel>[];
      json['categories'].forEach((v) {
        categories!.add(AlbumDataCategoriesModel.fromJson(v));
      });
    }
    albumId = json['albumId'];
    album = json['album'];
    translation = json['translation'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['imageSource'] = imageSource;
    data['fileSource'] = fileSource;
    data['minute'] = minute;
    data['second'] = second;
    data['singerName'] = singerName;
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    data['albumId'] = albumId;
    data['album'] = album;
    data['translation'] = translation;
    return data;
  }

  factory AlbumDataMusicModel.fromCategoryMusicModel(
      CategoryMusicsModel model) {
    return AlbumDataMusicModel(
        id: model.id,
        name: model.name,
        imageSource: model.imageSource,
        fileSource: model.fileSource,
        minute: model.minute,
        second: model.second,
        singerName: model.singerName ?? model.album?.singer?.name ?? "",
        albumId: model.albumId,
        translation: model.translation);
  }

  factory AlbumDataMusicModel.fromNewSongEntity(NewSongEntity model) {
    return AlbumDataMusicModel(
        id: model.id,
        name: model.name,
        imageSource: model.imageSource,
        fileSource: model.fileSource,
        minute: model.minute,
        second: model.second,
        singerName: model.singerName ?? model.album?.singer?.name ?? "",
        albumId: model.albumId,
        translation: model.translation);
  }
}

class AlbumDataCategoriesModel {
  int? id;
  String? imageSource;
  String? title;
  List<String>? musics;
  String? creationDate;

  AlbumDataCategoriesModel(
      {this.id, this.imageSource, this.title, this.musics, this.creationDate});

  AlbumDataCategoriesModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    imageSource = json['imageSource'];
    title = json['title'];
    musics = json['musics'].cast<String>();
    creationDate = json['creationDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['imageSource'] = imageSource;
    data['title'] = title;
    data['musics'] = musics;
    data['creationDate'] = creationDate;
    return data;
  }
}
