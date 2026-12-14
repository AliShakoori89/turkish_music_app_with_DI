import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';

class MiniPlayerModel {
  int? songID;
  String? songName;
  String? songsSingerName;
  String? songImagePath;
  String? songFilePath;
  String? minute;
  String? second;
  int? categoryID;
  int? albumID;
  List<AlbumDataMusicModel>? songList;
  String? translation;

  MiniPlayerModel(
      {required this.songID,
      required this.songName,
      required this.songsSingerName,
      required this.songImagePath,
      required this.songFilePath,
      required this.minute,
      required this.second,
      required this.categoryID,
      required this.albumID,
      required this.songList,
      required this.translation});

  // --------------------------
  // Convert Model → JSON
  // --------------------------
  Map<String, dynamic> toJson() {
    return {
      "songID": songID,
      "songName": songName,
      "songsSingerName": songsSingerName,
      "songImagePath": songImagePath,
      "songFilePath": songFilePath,
      "minute": minute,
      "second": second,
      "categoryID": categoryID,
      "albumID": albumID,
      "translation": translation,
      "songList": songList?.map((e) => e.toJson()).toList(),
    };
  }

  // --------------------------
  // Convert JSON → Model
  // --------------------------
  factory MiniPlayerModel.fromJson(Map<String, dynamic> json) {
    return MiniPlayerModel(
      songID: json["songID"],
      songName: json["songName"],
      songsSingerName: json["songsSingerName"],
      songImagePath: json["songImagePath"],
      songFilePath: json["songFilePath"],
      minute: json["minute"],
      second: json["second"],
      categoryID: json["categoryID"],
      albumID: json["albumID"],
      translation: json["translation"],
      songList: json["songList"] != null
          ? (json["songList"] as List)
              .map((e) => AlbumDataMusicModel.fromJson(e))
              .toList()
          : null,
    );
  }
}
