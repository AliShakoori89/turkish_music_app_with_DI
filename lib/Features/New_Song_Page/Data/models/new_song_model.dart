class NewSongModel {
  List<NewSongDataModel>? data;
  bool? success;
  String? message;
  int? lastPage;

  NewSongModel({this.data, this.success, this.message, this.lastPage});

  NewSongModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <NewSongDataModel>[];
      json['data'].forEach((v) {
        data!.add(NewSongDataModel.fromJson(v));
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

class NewSongDataModel {
  int? id;
  String? name;
  bool? isNew;
  int? playCount;
  String? imageSource;
  String? fileSource;
  String? minute;
  String? second;
  String? singerName;
  List<NewSongCategoriesModel>? categories;
  int? albumId;
  NewSongAlbumModel? album;
  String? creationDate;
  String? translation;

  NewSongDataModel(
      {this.id,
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
      this.translation});

  NewSongDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    isNew = json['isNew'];
    playCount = json['playCount'];
    imageSource = json['imageSource'];
    fileSource = json['fileSource'];
    minute = json['minute'];
    second = json['second'];
    singerName = json['singerName'];
    if (json['categories'] != null) {
      categories = <NewSongCategoriesModel>[];
      json['categories'].forEach((v) {
        categories!.add(NewSongCategoriesModel.fromJson(v));
      });
    }
    albumId = json['albumId'];
    album = json['album'] != null
        ? NewSongAlbumModel.fromJson(json['album'])
        : null;

    // Fallback for singerName
    if (singerName == null || singerName == "null" || singerName!.isEmpty) {
      singerName = album?.singer?.name;
    }

    creationDate = json['creationDate'];
    translation = json['translation'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['isNew'] = isNew;
    data['playCount'] = playCount;
    data['imageSource'] = imageSource;
    data['fileSource'] = fileSource;
    data['minute'] = minute;
    data['second'] = second;
    data['singerName'] = singerName;
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    data['albumId'] = albumId;
    if (album != null) {
      data['album'] = album!.toJson();
    }
    data['creationDate'] = creationDate;
    data['translation'] = translation;
    return data;
  }
}

class NewSongCategoriesModel {
  int? id;
  String? imageSource;
  String? title;
  String? creationDate;

  NewSongCategoriesModel(
      {this.id, this.imageSource, this.title, this.creationDate});

  NewSongCategoriesModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    imageSource = json['imageSource'];
    title = json['title'];
    creationDate = json['creationDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['imageSource'] = imageSource;
    data['title'] = title;
    data['creationDate'] = creationDate;
    return data;
  }
}

class NewSongAlbumModel {
  int? id;
  String? name;
  String? imageSource;
  int? singerId;
  bool? isNew;
  NewSongSingerModel? singer;

  NewSongAlbumModel(
      {this.id,
      this.name,
      this.imageSource,
      this.singerId,
      this.isNew,
      this.singer});

  NewSongAlbumModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    singerId = json['singerId'];
    isNew = json['isNew'];
    singer = json['singer'] != null
        ? NewSongSingerModel.fromJson(json['singer'])
        : null;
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
    return data;
  }
}

class NewSongSingerModel {
  int? id;
  String? name;
  String? imageSource;
  bool? isBest;

  NewSongSingerModel({this.id, this.name, this.imageSource, this.isBest});

  NewSongSingerModel.fromJson(Map<String, dynamic> json) {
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
