import 'package:sqflite/sqflite.dart';

class DatabaseMigration {
  static const recentlyPlaylistTable = 'RecentlyPlaylistTable';
  static const columnRecentlyPlayedPlayedAt = 'played_at';

  static Future<void> migrate(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 3) {
      final tables = await db.rawQuery(
        '''
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
          AND name = ?
        ''',
        [recentlyPlaylistTable],
      );

      if (tables.isEmpty) {
        await db.execute('''
          CREATE TABLE $recentlyPlaylistTable (
            songId INTEGER PRIMARY KEY AUTOINCREMENT,
            songName TEXT,
            singerName TEXT,
            imageFilePath TEXT,
            audioFilePath TEXT,
            audioFileMin TEXT,
            audioFileSec TEXT,
            albumName TEXT,
            audioFileAlbumId INTEGER,
            translation TEXT,
            $columnRecentlyPlayedPlayedAt INTEGER
          )
        ''');
        return;
      }

      final columns = await db.rawQuery(
        'PRAGMA table_info($recentlyPlaylistTable)',
      );

      final hasPlayedAt = columns.any(
        (column) => column['name'] == columnRecentlyPlayedPlayedAt,
      );

      if (!hasPlayedAt) {
        await db.execute('''
          ALTER TABLE $recentlyPlaylistTable
          ADD COLUMN $columnRecentlyPlayedPlayedAt INTEGER
        ''');
      }

      await db.execute('''
        UPDATE $recentlyPlaylistTable
        SET $columnRecentlyPlayedPlayedAt = ?
        WHERE $columnRecentlyPlayedPlayedAt IS NULL
      ''', [DateTime.now().millisecondsSinceEpoch]);
    }
  }
}
