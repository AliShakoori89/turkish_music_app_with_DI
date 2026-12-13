class NewAlbumModel {
  List<NewAlbumDataModel>? data;
  bool? success;
  String? message;
  int? lastPage;

  NewAlbumModel({this.data, this.success, this.message, this.lastPage});

  NewAlbumModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <NewAlbumDataModel>[];
      json['data'].forEach((v) {
        data!.add(NewAlbumDataModel.fromJson(v));
      });
    }
    success = json['success'];
    message = json['message'];
    lastPage = json['lastPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = {};
    if (data != null) {
      jsonData['data'] = data!.map((v) => v.toJson()).toList();
    }
    jsonData['success'] = success;
    jsonData['message'] = message;
    jsonData['lastPage'] = lastPage;
    return jsonData;
  }
}

class NewAlbumDataModel {
  int? id;
  String? name;
  String? imageSource;
  int? singerId;
  bool? isNew;
  NewAlbumSingerModel? singer;
  List<NewAlbumMusicsModel>? musics;

  NewAlbumDataModel(
      {this.id,
      this.name,
      this.imageSource,
      this.singerId,
      this.isNew,
      this.singer,
      this.musics});

  NewAlbumDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    singerId = json['singerId'];
    isNew = json['isNew'];
    singer = json['singer'] != null
        ? NewAlbumSingerModel.fromJson(json['singer'])
        : null;
    if (json['musics'] != null) {
      musics = <NewAlbumMusicsModel>[];
      json['musics'].forEach((v) {
        musics!.add(NewAlbumMusicsModel.fromJson(v));
      });
    }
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
    return data;
  }
}

class NewAlbumSingerModel {
  int? id;
  String? name;
  String? imageSource;
  bool? isBest;

  NewAlbumSingerModel({this.id, this.name, this.imageSource, this.isBest});

  NewAlbumSingerModel.fromJson(Map<String, dynamic> json) {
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

class NewAlbumMusicsModel {
  int? id;
  String? name;
  bool? isNew;
  int? playCount;
  String? imageSource;
  String? fileSource;
  String? minute;
  String? second;
  String? singerName;
  List<NewAlbumCategoriesModel>? categories;
  int? albumId;
  NewAlbumAlbumModel? album;
  String? creationDate;
  String? translation;

  NewAlbumMusicsModel(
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

  NewAlbumMusicsModel.fromJson(Map<String, dynamic> json) {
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
      categories = <NewAlbumCategoriesModel>[];
      json['categories'].forEach((v) {
        categories!.add(NewAlbumCategoriesModel.fromJson(v));
      });
    }
    albumId = json['albumId'];
    album = json['album'] != null
        ? NewAlbumAlbumModel.fromJson(json['album'])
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

class NewAlbumCategoriesModel {
  int? id;
  String? imageSource;
  String? title;
  String? creationDate;

  NewAlbumCategoriesModel(
      {this.id, this.imageSource, this.title, this.creationDate});

  NewAlbumCategoriesModel.fromJson(Map<String, dynamic> json) {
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

class NewAlbumAlbumModel {
  int? id;
  String? name;
  String? imageSource;
  int? singerId;
  bool? isNew;
  NewAlbumSingerModel? singer;

  NewAlbumAlbumModel(
      {this.id,
      this.name,
      this.imageSource,
      this.singerId,
      this.isNew,
      this.singer});

  NewAlbumAlbumModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    singerId = json['singerId'];
    isNew = json['isNew'];
    singer = json['singer'] != null
        ? NewAlbumSingerModel.fromJson(json['singer'])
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
