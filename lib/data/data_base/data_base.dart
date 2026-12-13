import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../Features/Play_Song_Page/Data/save_song_model.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static const _databaseName = "MusicDatabase.db";
  static const _databaseVersion = 2; // نسخه رو عوض کردم که migration انجام بشه

  static const recentlyPlaylistTable = 'RecentlyPlaylistTable';

  // نام ستون‌ها
  static const columnRecentlyPlayedSongId = 'songId';
  static const columnRecentlyPlayedSongName = 'songName';
  static const columnRecentlyPlayedSingerName = 'singerName';
  static const columnRecentlyPlayedImagePath = 'imageFilePath';
  static const columnRecentlyPlayedAudioFilePath = 'audioFilePath';
  static const columnRecentlyPlayedAudioFileMin = 'audioFileMin';
  static const columnRecentlyPlayedAudioFileSec = 'audioFileSec';
  static const columnRecentlyPlayedAlbumName = 'albumName';
  static const columnRecentlyPlayedAudioFileAlbumId = 'audioFileAlbumId';
  static const columnRecentlyPlayedTranslation = 'translation';
  static const columnRecentlyPlayedPlayedAt = 'played_at'; // ستون جدید

  static Database? _database;

  Future<Database> get database async =>
      _database ??= await _initiateDatabase();

  Future<Database> _initiateDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ساخت جدول جدید (با played_at)
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $recentlyPlaylistTable (
        $columnRecentlyPlayedSongId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnRecentlyPlayedSongName TEXT,
        $columnRecentlyPlayedSingerName TEXT,
        $columnRecentlyPlayedImagePath TEXT,
        $columnRecentlyPlayedAudioFilePath TEXT,
        $columnRecentlyPlayedAudioFileMin TEXT,
        $columnRecentlyPlayedAudioFileSec TEXT,
        $columnRecentlyPlayedAlbumName TEXT,
        $columnRecentlyPlayedAudioFileAlbumId INTEGER,
        $columnRecentlyPlayedTranslation TEXT,
        $columnRecentlyPlayedPlayedAt INTEGER DEFAULT (cast(strftime('%s', 'now') as int))
      )
    ''');
  }

  // اگر کاربر قبلاً اپ رو نصب کرده بود، جدول قدیمی رو حذف می‌کنیم و دوباره می‌سازیم
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS $recentlyPlaylistTable');
      await _onCreate(db, newVersion);
    }
  }

  // ذخیره آهنگ: اول حذف کن، بعد دوباره اضافه کن → همیشه جدیدترین بالا باشه
  Future<bool> saveRecentlyPlayedSong(SaveSongModel song) async {
    var db = await database;

    // ۱. حذف نسخه قبلی همین آهنگ (بر اساس مسیر فایل) برای جلوگیری از تکرار و بروزرسانی ترتیب
    await db.delete(
      recentlyPlaylistTable,
      where: '$columnRecentlyPlayedAudioFilePath = ?',
      whereArgs: [song.audioFilePath],
    );

    // ۲. اضافه کردن مجدد با زمان جدید
    Map<String, dynamic> songMap = song.toJson();
    songMap['played_at'] = DateTime.now().millisecondsSinceEpoch;

    await db.insert(
      recentlyPlaylistTable,
      songMap,
    );

    return true;
  }

  // گرفتن فقط ۳۰ تا آهنگ آخر، از جدید به قدیم
  Future<List<SaveSongModel>> getAllRecentlyPlayedSong() async {
    var db = await database;
    var listMap = await db.rawQuery('''
      SELECT * FROM $recentlyPlaylistTable 
      ORDER BY $columnRecentlyPlayedPlayedAt DESC 
      LIMIT 30
    ''');

    return listMap.map((m) => SaveSongModel.fromJson(m)).toList();
  }
}
