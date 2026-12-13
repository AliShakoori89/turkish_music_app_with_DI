class PlaylistModel {
  PlayListDataModel? data;
  bool? success;
  String? message;
  int? lastPage;

  PlaylistModel({this.data, this.success, this.message, this.lastPage});

  PlaylistModel.fromJson(Map<String, dynamic> json) {
    data =
        json['data'] != null ? PlayListDataModel.fromJson(json['data']) : null;
    success = json['success'];
    message = json['message'];
    lastPage = json['lastPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['success'] = success;
    data['message'] = message;
    data['lastPage'] = lastPage;
    return data;
  }
}

class PlayListDataModel {
  int? id;
  int? userId;
  List<PlaylistMusicModel>? musics;
  List<NewMusics>? newMusics;

  PlayListDataModel({this.id, this.userId, this.musics, this.newMusics});

  PlayListDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    if (json['musics'] != null) {
      musics = <PlaylistMusicModel>[];
      json['musics'].forEach((v) {
        musics!.add(PlaylistMusicModel.fromJson(v));
      });
    }
    if (json['newMusics'] != null) {
      newMusics = <NewMusics>[];
      json['newMusics'].forEach((v) {
        newMusics!.add(NewMusics.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['userId'] = userId;
    if (musics != null) {
      data['musics'] = musics!.map((v) => v.toJson()).toList();
    }
    if (newMusics != null) {
      data['newMusics'] = newMusics!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PlaylistMusicModel {
  int? id;
  String? name;
  String? imageSource;
  String? fileSource;
  String? minute;
  String? second;
  List<PlaylistCategoriesModel>? categories;
  String? singerName;
  int? albumId;
  PlaylistAlbumModel? album;
  String? translation;

  PlaylistMusicModel(
      {this.id,
      this.name,
      this.imageSource,
      this.fileSource,
      this.minute,
      this.second,
      this.categories,
      this.singerName,
      this.albumId,
      this.album,
      this.translation});

  PlaylistMusicModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    fileSource = json['fileSource'];
    minute = json['minute'];
    second = json['second'];
    if (json['categories'] != null) {
      categories = <PlaylistCategoriesModel>[];
      json['categories'].forEach((v) {
        categories!.add(PlaylistCategoriesModel.fromJson(v));
      });
    }
    singerName = json['singerName'];
    albumId = json['albumId'];
    album = json['album'] != null
        ? PlaylistAlbumModel.fromJson(json['album'])
        : null;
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
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    data['singerName'] = singerName;
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    data['albumId'] = albumId;
    if (album != null) {
      data['album'] = album!.toJson();
    }
    data['translation'] = translation;
    return data;
  }
}

class PlaylistCategoriesModel {
  int? id;
  String? imageSource;
  String? title;
  List<String>? musics;
  String? creationDate;

  PlaylistCategoriesModel(
      {this.id, this.imageSource, this.title, this.musics, this.creationDate});

  PlaylistCategoriesModel.fromJson(Map<String, dynamic> json) {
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

class PlaylistAlbumModel {
  int? id;
  String? name;
  String? imageSource;
  int? singerId;
  bool? isNew;
  PlaylistSingerModel? singer;
  List<String>? musics;

  PlaylistAlbumModel(
      {this.id,
      this.name,
      this.imageSource,
      this.singerId,
      this.isNew,
      this.singer,
      this.musics});

  PlaylistAlbumModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageSource = json['imageSource'];
    singerId = json['singerId'];
    isNew = json['isNew'];
    singer = json['singer'] != null
        ? PlaylistSingerModel.fromJson(json['singer'])
        : null;
    musics = json['musics'].cast<String>();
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
    data['musics'] = musics;
    return data;
  }
}

class PlaylistSingerModel {
  int? id;
  String? name;
  String? imageSource;
  bool? isBest;

  PlaylistSingerModel({this.id, this.name, this.imageSource, this.isBest});

  PlaylistSingerModel.fromJson(Map<String, dynamic> json) {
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

class NewMusics {
  int? id;
  String? name;
  String? minute;
  String? second;
  String? imageSource;
  String? fileSource;
  int? singerId;
  PlaylistSingerModel? singer;

  NewMusics(
      {this.id,
      this.name,
      this.minute,
      this.second,
      this.imageSource,
      this.fileSource,
      this.singerId,
      this.singer});

  NewMusics.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    minute = json['minute'];
    second = json['second'];
    imageSource = json['imageSource'];
    fileSource = json['fileSource'];
    singerId = json['singerId'];
    singer = json['singer'] != null
        ? PlaylistSingerModel.fromJson(json['singer'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['minute'] = minute;
    data['second'] = second;
    data['imageSource'] = imageSource;
    data['fileSource'] = fileSource;
    data['singerId'] = singerId;
    if (singer != null) {
      data['singer'] = singer!.toJson();
    }
    return data;
  }
}
